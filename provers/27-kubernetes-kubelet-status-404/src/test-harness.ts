/**
 * Bounded Prover 27: Kubernetes Kubelet StatusManager 404 Retry Storm
 *
 * Executes:
 * 1. Native reproduction of unbounded 404 Get() loop when Pod is deleted before RemoveOrphanedStatuses
 * 2. Native verification of immediate 404 cache eviction
 * 3. Formal distrib-core bounded model proof (BLOCKED -> APPROVED)
 */

import assert from "node:assert";
import { resolve } from "node:path";
import { UnpatchedKubeletStatusManager } from "./status-manager.ts";
import { PatchedKubeletStatusManager } from "./status-manager.patched.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 27: KUBELET STATUS MANAGER 404 RETRY STORM");
  console.log("=".repeat(78));

  // PHASE 1: Unpatched 404 retry storm
  console.log("\n[PHASE 1] Executing Unpatched StatusManager 404 Loop...");
  const unpatched = new UnpatchedKubeletStatusManager();
  unpatched.serverDeletePod();
  for (let i = 0; i < 5; i++) {
    assert.strictEqual(unpatched.syncTick(), "404_ignored");
  }
  assert.strictEqual(unpatched.getCalls404, 5, "Unpatched StatusManager keeps hammering API server with 404 Get()");
  console.log(`  -> [VERIFIED FAILURE] 5 sync ticks produced ${unpatched.getCalls404} repeated 404 Get() calls.`);

  // PHASE 2: Patched 404 cache eviction
  console.log("\n[PHASE 2] Executing Patched 404 Cache Eviction...");
  const patched = new PatchedKubeletStatusManager();
  patched.serverDeletePod();
  assert.strictEqual(patched.syncTick(), "404_ignored");
  for (let i = 0; i < 4; i++) {
    assert.strictEqual(patched.syncTick(), "noop");
  }
  assert.strictEqual(patched.getCalls404, 1, "Patched StatusManager must stop after 1st 404");
  console.log(`  -> [VERIFIED FIX] 5 sync ticks produced only ${patched.getCalls404} 404 Get() call.`);

  // PHASE 3: DISTRIB bounded model audit & patch verification
  console.log("\n[PHASE 3] Executing Formal DISTRIB Bounded Model Proof...");
  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");

  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED", "Baseline unpatched StatusManager must be BLOCKED");

  const verifyRes = await runVerifyOnConfig(
    configPath,
    ["enforce_idempotency", "fencing_token_enabled", "shed_at_threshold"],
    42,
  );
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED", "Idempotent + shed_at_threshold patch must be APPROVED");

  console.log("\n" + "=".repeat(78));
  console.log(" PROVER 27 COMPLETE: 404 RETRY STORM FALSIFIED & FIX VERIFIED");
  console.log("=".repeat(78));
}

run().catch((err) => {
  console.error("PROVER 27 FAILED:", err);
  process.exit(1);
});
