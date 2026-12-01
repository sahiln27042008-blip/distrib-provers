import * as fs from "node:fs";
import * as path from "node:path";

const ROOT = path.resolve(import.meta.dirname, "..");
const PROVERS_DIR = path.join(ROOT, "provers");
const OUT_DIR = path.join(ROOT, "docs");
const CASES_DIR = path.join(OUT_DIR, "cases");
const REPO_URL = "https://github.com/sahiln27042008-blip/distrib-provers";

interface CaseEntry {
  id: string;
  num: number;
  slug: string;
  title: string;
  category: "kubernetes" | "etcd" | "temporal" | "outages";
  categoryLabel: string;
  description: string;
  markdown: string;
  docFile: string | null;
  testCmd: string;
  substrates: string[];
  consonants: string[];
  hasTla: boolean;
}

function escapeHtml(str: string): string {
  return str
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function renderInline(text: string): string {
  let out = escapeHtml(text);
  out = out.replace(/`([^`]+)`/g, "<code>$1</code>");
  out = out.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
  out = out.replace(/\*([^*]+)\*/g, "<em>$1</em>");
  out = out.replace(/\[([^\]]+)\]\((https?:\/\/[^)]+)\)/g, '<a href="$2" target="_blank" rel="noopener">$1</a>');
  return out;
}

function markdownToHtml(md: string): string {
  const lines = md.replace(/\r\n/g, "\n").split("\n");
  const html: string[] = [];
  let inCode = false;
  let codeLang = "";
  let codeBuf: string[] = [];
  let inList = false;
  let inQuote = false;

  const closeList = () => {
    if (inList) {
      html.push("</ul>");
      inList = false;
    }
  };
  const closeQuote = () => {
    if (inQuote) {
      html.push("</blockquote>");
      inQuote = false;
    }
  };

  for (const raw of lines) {
    if (raw.trim().startsWith("```")) {
      closeList();
      closeQuote();
      if (!inCode) {
        inCode = true;
        codeLang = raw.trim().slice(3).trim();
        codeBuf = [];
      } else {
        html.push(`<pre><code class="lang-${escapeHtml(codeLang)}">${escapeHtml(codeBuf.join("\n"))}</code></pre>`);
        inCode = false;
      }
      continue;
    }
    if (inCode) {
      codeBuf.push(raw);
      continue;
    }

    const line = raw.trimEnd();
    if (line.trim() === "") {
      closeList();
      closeQuote();
      continue;
    }
    if (line.trim() === "---") {
      closeList();
      closeQuote();
      html.push("<hr />");
      continue;
    }
    if (line.startsWith("### ")) {
      closeList();
      closeQuote();
      html.push(`<h3>${renderInline(line.slice(4))}</h3>`);
      continue;
    }
    if (line.startsWith("## ")) {
      closeList();
      closeQuote();
      html.push(`<h2>${renderInline(line.slice(3))}</h2>`);
      continue;
    }
    if (line.startsWith("# ")) {
      closeList();
      closeQuote();
      html.push(`<h1>${renderInline(line.slice(2))}</h1>`);
      continue;
    }
    if (line.startsWith("> ")) {
      closeList();
      if (!inQuote) {
        html.push("<blockquote>");
        inQuote = true;
      }
      html.push(`<p>${renderInline(line.slice(2))}</p>`);
      continue;
    }
    if (/^[-*]\s+/.test(line.trim())) {
      closeQuote();
      if (!inList) {
        html.push("<ul>");
        inList = true;
      }
      html.push(`<li>${renderInline(line.trim().replace(/^[-*]\s+/, ""))}</li>`);
      continue;
    }

    closeList();
    closeQuote();
    html.push(`<p>${renderInline(line)}</p>`);
  }
  closeList();
  closeQuote();
  return html.join("\n");
}

function getCategory(num: number): { category: CaseEntry["category"]; label: string } {
  if (num >= 26 && num <= 30) return { category: "kubernetes", label: "Kubernetes" };
  if (num >= 31 && num <= 35) return { category: "etcd", label: "etcd / Raft" };
  if (num >= 36 && num <= 40) return { category: "temporal", label: "Temporal" };
  return { category: "outages", label: "Production Outage" };
}

const CSS = `:root {
  --bg: #0b0e14;
  --surface: #121722;
  --surface-hover: #171e2c;
  --border: #232c3d;
  --text: #e6edf3;
  --muted: #8b949e;
  --accent: #58a6ff;
  --green: #3fb950;
  --amber: #d29922;
  --mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
  --sans: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
}
* { box-sizing: border-box; }
body {
  margin: 0;
  background: var(--bg);
  color: var(--text);
  font-family: var(--sans);
  line-height: 1.6;
}
a { color: var(--accent); text-decoration: none; }
a:hover { text-decoration: underline; }
.wrap { max-width: 1120px; margin: 0 auto; padding: 32px 20px 64px; }
header.hero {
  border-bottom: 1px solid var(--border);
  padding-bottom: 24px;
  margin-bottom: 24px;
}
.eyebrow {
  font-family: var(--mono);
  font-size: 12px;
  color: var(--green);
  text-transform: uppercase;
  letter-spacing: 0.08em;
}
h1.site-title {
  margin: 8px 0 8px;
  font-size: 28px;
  font-weight: 700;
  letter-spacing: -0.02em;
}
.subtitle { color: var(--muted); max-width: 760px; margin: 0 0 16px; }
.stats {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  font-family: var(--mono);
  font-size: 12px;
}
.stat {
  background: var(--surface);
  border: 1px solid var(--border);
  padding: 6px 10px;
  border-radius: 6px;
}
.controls {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  align-items: center;
  margin-bottom: 20px;
}
.search {
  flex: 1;
  min-width: 240px;
  background: var(--surface);
  border: 1px solid var(--border);
  color: var(--text);
  padding: 10px 14px;
  border-radius: 8px;
  font-size: 14px;
}
.filters { display: flex; flex-wrap: wrap; gap: 8px; }
.filter-btn {
  background: var(--surface);
  border: 1px solid var(--border);
  color: var(--muted);
  padding: 8px 12px;
  border-radius: 8px;
  cursor: pointer;
  font-size: 13px;
}
.filter-btn.active {
  color: var(--text);
  border-color: var(--accent);
  background: rgba(88, 166, 255, 0.12);
}
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(330px, 1fr));
  gap: 14px;
}
.card {
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 16px;
  transition: border-color 0.15s, background 0.15s;
}
.card:hover { border-color: var(--accent); background: var(--surface-hover); }
.card-top { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-bottom: 8px; }
.num { font-family: var(--mono); font-size: 12px; color: var(--muted); }
.badge {
  font-family: var(--mono);
  font-size: 11px;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--border);
  color: var(--text);
}
.badge.kubernetes { border-color: #326ce5; color: #79b8ff; }
.badge.etcd { border-color: #419eda; color: #7ee787; }
.badge.temporal { border-color: #8957e5; color: #d2a8ff; }
.badge.outages { border-color: #d29922; color: #f2cc60; }
.card h2 { margin: 0 0 8px; font-size: 16px; line-height: 1.35; }
.card p { margin: 0 0 12px; font-size: 13px; color: var(--muted); }
.tags { display: flex; flex-wrap: wrap; gap: 6px; font-family: var(--mono); font-size: 11px; }
.tag { background: rgba(255,255,255,0.04); border: 1px solid var(--border); padding: 2px 6px; border-radius: 4px; color: var(--muted); }
.tag.tla { color: var(--green); border-color: rgba(63,185,80,0.4); }
article.case {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 28px;
}
article.case h1 { margin-top: 0; font-size: 24px; }
article.case h2 { margin-top: 28px; font-size: 18px; border-bottom: 1px solid var(--border); padding-bottom: 6px; }
article.case h3 { margin-top: 20px; font-size: 15px; }
article.case pre {
  background: #090c10;
  border: 1px solid var(--border);
  padding: 14px;
  border-radius: 8px;
  overflow-x: auto;
  font-family: var(--mono);
  font-size: 12.5px;
}
article.case code {
  font-family: var(--mono);
  font-size: 0.9em;
  background: rgba(255,255,255,0.06);
  padding: 2px 5px;
  border-radius: 4px;
}
article.case pre code { background: none; padding: 0; }
article.case blockquote {
  margin: 12px 0;
  padding: 8px 14px;
  border-left: 3px solid var(--accent);
  background: rgba(88,166,255,0.06);
  color: var(--muted);
}
.meta-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-bottom: 18px;
  font-family: var(--mono);
  font-size: 12px;
  color: var(--muted);
}
.nav-top { margin-bottom: 18px; font-family: var(--mono); font-size: 13px; display: flex; justify-content: space-between; }
`;

function main() {
  const pkgRoot = JSON.parse(fs.readFileSync(path.join(ROOT, "package.json"), "utf-8"));
  const scripts: Record<string, string> = pkgRoot.scripts || {};
  const cmdByFolder = new Map<string, string>();
  for (const [k, v] of Object.entries(scripts)) {
    const m = v.match(/provers\/([^\s&]+)/);
    if (m) cmdByFolder.set(m[1], `npm run ${k}`);
  }

  const dirs = fs.readdirSync(PROVERS_DIR, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name)
    .sort();

  const cases: CaseEntry[] = [];

  for (const dir of dirs) {
    const full = path.join(PROVERS_DIR, dir);
    const numMatch = dir.match(/^(\d+)-/);
    const num = numMatch ? parseInt(numMatch[1], 10) : 0;
    const { category, label } = getCategory(num);

    const pkgPath = path.join(full, "package.json");
    const pkg = fs.existsSync(pkgPath) ? JSON.parse(fs.readFileSync(pkgPath, "utf-8")) : {};
    const cfgPath = path.join(full, "baseline.config.json");
    const cfg = fs.existsSync(cfgPath) ? JSON.parse(fs.readFileSync(cfgPath, "utf-8")) : {};

    const substrates = new Set<string>();
    const consonants = new Set<string>();
    for (const n of cfg.nodes || []) {
      for (const s of n.substrates || []) if (s.vowel) substrates.add(String(s.vowel));
      for (const c of n.consonants || []) if (c.kind) consonants.add(String(c.kind));
    }

    const postmortemPath = path.join(full, "POSTMORTEM.md");
    const readmePath = path.join(full, "README.md");
    let docFile: string | null = null;
    let md = "";
    if (fs.existsSync(postmortemPath)) {
      docFile = "POSTMORTEM.md";
      md = fs.readFileSync(postmortemPath, "utf-8");
    } else if (fs.existsSync(readmePath)) {
      docFile = "README.md";
      md = fs.readFileSync(readmePath, "utf-8");
    }

    const heading = md.split(/\r?\n/).find((l) => l.startsWith("# "));
    const title = heading ? heading.replace(/^#\s+/, "").trim() : (pkg.description || dir);
    const summaryLine = md
      .split(/\r?\n/)
      .map((l) => l.trim())
      .find((l) => l && !l.startsWith("#") && !l.startsWith("---") && !l.startsWith("```") && !l.startsWith("> **Deterministic"));
    const description = (summaryLine || pkg.description || "").replace(/^>\s*/, "").slice(0, 180);

    cases.push({
      id: String(num).padStart(2, "0"),
      num,
      slug: dir,
      title,
      category,
      categoryLabel: label,
      description,
      markdown: md || `# ${title}\n\n${pkg.description || "Deterministic prover case study."}\n\nRun locally:\n\n\`\`\`bash\n${cmdByFolder.get(dir) || `cd provers/${dir} && node src/test-harness.ts`}\n\`\`\``,
      docFile,
      testCmd: cmdByFolder.get(dir) || `cd provers/${dir} && node src/test-harness.ts`,
      substrates: [...substrates],
      consonants: [...consonants],
      hasTla: num >= 26,
    });
  }

  fs.mkdirSync(CASES_DIR, { recursive: true });
  fs.writeFileSync(path.join(OUT_DIR, "style.css"), CSS, "utf-8");
  fs.writeFileSync(path.join(OUT_DIR, ".nojekyll"), "", "utf-8");

  for (const c of cases) {
    const bodyHtml = markdownToHtml(c.markdown);
    const ghFolder = `${REPO_URL}/tree/master/provers/${c.slug}`;
    const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>${escapeHtml(c.title)} | DISTRIB Case Studies</title>
  <link rel="stylesheet" href="../style.css" />
</head>
<body>
  <div class="wrap">
    <div class="nav-top">
      <a href="../index.html">&larr; All ${cases.length} Case Studies</a>
      <a href="${ghFolder}" target="_blank" rel="noopener">View Prover Source on GitHub &rarr;</a>
    </div>
    <article class="case">
      <div class="meta-bar">
        <span class="badge ${c.category}">${c.categoryLabel}</span>
        <span>Prover #${c.id}</span>
        ${c.hasTla ? '<span class="tag tla">TLA+ / TLC2 + DISTRIB</span>' : '<span class="tag">DISTRIB</span>'}
        <span>Cmd: <code>${escapeHtml(c.testCmd)}</code></span>
      </div>
      ${bodyHtml}
    </article>
  </div>
</body>
</html>`;
    fs.writeFileSync(path.join(CASES_DIR, `${c.slug}.html`), html, "utf-8");
  }

  const cardsHtml = cases
    .map(
      (c) => `<a class="card" href="cases/${c.slug}.html" data-cat="${c.category}" data-search="${escapeHtml((c.title + " " + c.slug + " " + c.description + " " + c.substrates.join(" ") + " " + c.consonants.join(" ")).toLowerCase())}">
        <div>
          <div class="card-top">
            <span class="num">#${c.id}</span>
            <span class="badge ${c.category}">${c.categoryLabel}</span>
          </div>
          <h2>${escapeHtml(c.title)}</h2>
          <p>${escapeHtml(c.description)}</p>
        </div>
        <div class="tags">
          ${c.hasTla ? '<span class="tag tla">TLA+/TLC2</span>' : '<span class="tag">DISTRIB</span>'}
          ${c.substrates.slice(0, 3).map((s) => `<span class="tag">${escapeHtml(s)}</span>`).join("")}
          ${c.consonants.slice(0, 2).map((k) => `<span class="tag">${escapeHtml(k)}</span>`).join("")}
        </div>
      </a>`
    )
    .join("\n");

  const indexHtml = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>DISTRIB Distributed Systems Case Studies (${cases.length} Provers)</title>
  <link rel="stylesheet" href="style.css" />
</head>
<body>
  <div class="wrap">
    <header class="hero">
      <div class="eyebrow">DISTRIB + TLA+/TLC2 Verification Portfolio</div>
      <h1 class="site-title">Distributed Systems Failure Case Studies</h1>
      <p class="subtitle">Executable outage reproductions, formal TLA+/TLC2 counterexamples, and verified architectural fixes across Kubernetes, etcd/Raft, Temporal, and production cloud incidents.</p>
      <div class="stats">
        <span class="stat">${cases.length} Verified Provers</span>
        <span class="stat">15 TLA+/TLC2 Codebase Audits</span>
        <span class="stat">25 Production Outage Models</span>
        <a class="stat" href="${REPO_URL}" target="_blank" rel="noopener">GitHub Repository &rarr;</a>
      </div>
    </header>

    <div class="controls">
      <input id="search" class="search" type="search" placeholder="Search by system, bug class, substrate (LEASE, LOG, CELL, CHANNEL)..." />
      <div class="filters">
        <button class="filter-btn active" data-filter="all">All (${cases.length})</button>
        <button class="filter-btn" data-filter="kubernetes">Kubernetes (5)</button>
        <button class="filter-btn" data-filter="etcd">etcd / Raft (5)</button>
        <button class="filter-btn" data-filter="temporal">Temporal (5)</button>
        <button class="filter-btn" data-filter="outages">Outages (25)</button>
      </div>
    </div>

    <div class="grid" id="grid">
      ${cardsHtml}
    </div>
  </div>
  <script>
    const search = document.getElementById("search");
    const buttons = document.querySelectorAll(".filter-btn");
    const cards = document.querySelectorAll(".card");
    let activeCat = "all";

    function applyFilters() {
      const q = search.value.trim().toLowerCase();
      for (const card of cards) {
        const matchCat = activeCat === "all" || card.dataset.cat === activeCat;
        const matchQuery = !q || card.dataset.search.includes(q);
        card.style.display = matchCat && matchQuery ? "flex" : "none";
      }
    }

    search.addEventListener("input", applyFilters);
    for (const btn of buttons) {
      btn.addEventListener("click", () => {
        buttons.forEach((b) => b.classList.remove("active"));
        btn.classList.add("active");
        activeCat = btn.dataset.filter;
        applyFilters();
      });
    }
  </script>
</body>
</html>`;

  fs.writeFileSync(path.join(OUT_DIR, "index.html"), indexHtml, "utf-8");
  console.log(`Generated ${cases.length} case study pages in ${OUT_DIR}`);
}

main();
