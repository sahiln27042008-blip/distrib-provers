// Runs VibeKit's real executeCommand/generateCode source against real git in a temp repo.
// Run: node --experimental-transform-types src/repro.mjs <path to vibekit>/packages/sdk/src/agents/base.ts
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { execFileSync, spawnSync } from "node:child_process";
import { pathToFileURL } from "node:url";

const here = fs.mkdtempSync(path.join(os.tmpdir(), "vk-out-"));
const log = path.join(here, "repro.log");
fs.writeFileSync(log, "");
const say = (s) => fs.appendFileSync(log, s + "\n");

const bash = ["C:/Program Files/Git/bin/bash.exe", "/bin/bash"].find((p) => fs.existsSync(p));
if (!bash) throw new Error("bash not found");

const root = fs.mkdtempSync(path.join(os.tmpdir(), "vk-repro-")).replace(/\\/g, "/");

// Throws on non-zero exit (assumed to match E2B; confirm separately).
const sbx = {
  sandboxId: "stub",
  commands: {
    async run(cmd) {
      const r = spawnSync(bash, ["-c", cmd], { encoding: "utf8" });
      say(`  $ ${cmd.replaceAll(root, "<tmp>")}\n    exit=${r.status}${r.status ? " " + r.stderr.trim().replaceAll(root, "<tmp>") : ""}`);
      if (r.status !== 0) throw new Error(r.stderr);
      return { exitCode: 0, stdout: r.stdout, stderr: r.stderr };
    },
  },
};

// Extract the real code, unmodified.
const src = fs.readFileSync(process.argv[2], "utf8");
const cut = (from, to) => {
  const a = src.indexOf(from), b = src.indexOf(to);
  if (a < 0 || b <= a) throw new Error("marker not found: " + from);
  return src.slice(a, b);
};
const gen = path.join(here, "vibekit_extracted.ts");
fs.writeFileSync(gen, `${cut("class StreamingBuffer", "export interface BaseAgentConfig")}
export class Harness {
  WORKING_DIR: string; config: any; sbx: any; currentBranch: any; currentWorktreeDir: any; lastPrompt: any;
  constructor(dir: string, config: any, sbx: any) { this.WORKING_DIR = dir; this.config = config; this.sbx = sbx; }
  async getSandbox() { return this.sbx; }
  getMkdirCommand(p: string) { return \`mkdir -p \${p} || true\`; }
  getCommandConfig(_p: string, _m?: string) { return { command: "git rev-parse --abbrev-ref HEAD", errorPrefix: "stub" }; }
${cut("  public async executeCommand(", "  public async generateCode(")}
${cut("  public async generateCode(", "  public async pushToBranch(")}
}
`);
const { Harness } = await import(pathToFileURL(gen).href);

const git = (dir, ...args) => execFileSync("git", ["-C", dir, ...args], { encoding: "utf8" }).trim();
const commit = (dir, text, msg) => {
  fs.writeFileSync(`${dir}/file.txt`, text);
  git(dir, "add", "-A");
  git(dir, "commit", "-m", msg);
};
function setup(name) {
  const origin = `${root}/${name}-origin.git`, repo = `${root}/${name}`;
  execFileSync("git", ["init", "--bare", "-b", "main", origin]);
  execFileSync("git", ["clone", origin, repo], { stdio: "ignore" });
  git(repo, "config", "user.email", "repro@example.com");
  git(repo, "config", "user.name", "repro");
  git(repo, "checkout", "-B", "main");
  commit(repo, "main\n", "init");
  git(repo, "push", "-u", "origin", "main");
  return repo;
}
const messages = [];
const callbacks = { onUpdate: (m) => messages.push(m.replaceAll(root, "<tmp>")) };
const make = (repo, worktrees) => new Harness(repo, { worktrees: { enabled: worktrees } }, sbx);
const skipped = () => messages.splice(0).filter((m) => m.includes("skipping"));
const HEAD = "git rev-parse --abbrev-ref HEAD";

say("== A: worktree mode, same branch twice");
{
  const h = make(setup("a"), true);
  for (const n of [1, 2]) {
    const r = await h.executeCommand(HEAD, { branch: "feat", callbacks });
    say(`A call ${n}: asked=feat ran_on=${r.stdout.trim()} msg=${JSON.stringify(skipped())}`);
  }
}

say("== B: worktree mode, existing branch with one unpushed commit");
{
  const repo = setup("b");
  git(repo, "checkout", "-b", "feat2");
  commit(repo, "local work\n", "unpushed");
  git(repo, "checkout", "main");
  const count = () => git(repo, "rev-list", "--count", "origin/main..feat2");
  const before = count();
  await make(repo, true).executeCommand(HEAD, { branch: "feat2", callbacks });
  say(`B unpushed commits on feat2: before=${before} after=${count()}`);
  skipped();
}

for (const dirty of [false, true]) {
  say(`== C: generateCode, ${dirty ? "uncommitted change blocks checkout" : "control, clean tree"}`);
  const repo = setup(dirty ? "c-dirty" : "c-clean");
  git(repo, "checkout", "-b", "other");
  commit(repo, "other\n", "other");
  git(repo, "push", "-u", "origin", "other");
  git(repo, "checkout", "main");
  if (dirty) fs.writeFileSync(`${repo}/file.txt`, "uncommitted\n");
  const r = await make(repo, false).generateCode("x", "code", "other", [], callbacks);
  say(`C asked=other ran_on=${r.stdout.trim()} msg=${JSON.stringify(skipped())}`);
}

fs.rmSync(root, { recursive: true, force: true });
say("DONE");
console.log(fs.readFileSync(log, "utf8"));
