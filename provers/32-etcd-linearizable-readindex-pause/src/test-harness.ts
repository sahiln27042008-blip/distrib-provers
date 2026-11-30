import assert from "node:assert";
import { resolve } from "node:path";
import { UnsyncedReadIndexNode, LinearizableReadIndexNode } from "./readindex.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 32: ETCD LINEARIZABLE READINDEX PROCESS PAUSE");
  console.log("=".repeat(78));

  const unpatched = new UnsyncedReadIndexNode();
  unpatched.writeCommit();
  unpatched.startRead();
  assert.strictEqual(unpatched.serveRead(), 1);
  assert.ok(unpatched.servedRev < unpatched.minCommitAtStart);
  console.log("  -> [VERIFIED FAILURE] Paused follower served stale revision 1 after commitIndex 2.");

  const patched = new LinearizableReadIndexNode();
  patched.writeCommit();
  patched.startRead();
  assert.strictEqual(patched.serveRead(), 0); // Blocked until appliedIndex catches up
  patched.applyPending();
  assert.strictEqual(patched.serveRead(), 2);
  console.log("  -> [VERIFIED FIX] LinearizableReadNotify barrier held until appliedIndex >= readIndex.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 32 FAILED:", err); process.exit(1); });
