import assert from "node:assert";
import { resolve } from "node:path";
import { UnboundedVictimWatchStore, BoundedCompactionWatchStore } from "./watch-store.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 34: ETCD MVCC WATCH COMPACTION & VICTIM BACKLOG");
  console.log("=".repeat(78));

  const unpatched = new UnboundedVictimWatchStore();
  unpatched.syncWatchersStep();
  unpatched.syncWatchersStep();
  unpatched.syncWatchersStep();
  assert.strictEqual(unpatched.victimBacklog, 3);
  console.log("  -> [VERIFIED FAILURE] Slow compacted watcher accumulated victimBacklog=3.");

  const patched = new BoundedCompactionWatchStore();
  patched.syncWatchersStep();
  patched.syncWatchersStep();
  assert.strictEqual(patched.compactedSent, true);
  assert.strictEqual(patched.victimBacklog, 0);
  console.log("  -> [VERIFIED FIX] ErrCompacted emitted and watcher evicted cleanly (victimBacklog=0).");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 34 FAILED:", err); process.exit(1); });
