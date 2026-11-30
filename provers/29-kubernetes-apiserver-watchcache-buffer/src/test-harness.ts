import assert from "node:assert";
import { resolve } from "node:path";
import { UnpatchedWatchCache, PatchedWatchCache } from "./watch-cache.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 29: K8S APISERVER WATCHCACHE CYCLIC BUFFER EVICTION");
  console.log("=".repeat(78));

  // PHASE 1: Unpatched cyclic buffer overwrite -> 410 / re-list
  const unpatched = new UnpatchedWatchCache(2);
  unpatched.writeEvent();
  unpatched.writeEvent();
  assert.strictEqual(unpatched.watcherPoll(), "too_old_relist");
  assert.strictEqual(unpatched.missedEvents, true);
  assert.strictEqual(unpatched.relistCount, 1);
  console.log("  -> [VERIFIED FAILURE] Cyclic buffer overwrote watcherRV, forcing full re-list.");

  // PHASE 2: Patched window retention
  const patched = new PatchedWatchCache(2);
  assert.strictEqual(patched.writeEvent(), true);
  assert.strictEqual(patched.writeEvent(), false); // Backpressure protects active watcher window
  assert.strictEqual(patched.watcherPoll(), "ok");
  assert.strictEqual(patched.missedEvents, false);
  console.log("  -> [VERIFIED FIX] Watcher window retained; zero missed events.");

  // PHASE 3: DISTRIB bounded model audit & patch verification
  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(
    configPath,
    ["enforce_idempotency", "fencing_token_enabled", "shed_at_threshold"],
    42,
  );
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");

  console.log("=".repeat(78));
  console.log(" PROVER 29 COMPLETE: WATCHCACHE EVICTION FALSIFIED & FIX VERIFIED");
  console.log("=".repeat(78));
}

run().catch((err) => {
  console.error("PROVER 29 FAILED:", err);
  process.exit(1);
});
