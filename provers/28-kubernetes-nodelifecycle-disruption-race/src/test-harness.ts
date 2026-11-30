/**
 * Bounded Prover 28: Kubernetes NodeLifecycleController Taint vs. Disruption Race
 *
 * Executes:
 * 1. Native reproduction of NoExecute taint landing during full_disruption mode
 * 2. Native verification of disruption-fenced taint commit
 * 3. Formal distrib-core bounded model proof (BLOCKED -> APPROVED)
 */

import assert from "node:assert";
import { resolve } from "node:path";
import { UnpatchedNodeLifecycleController } from "./nodelifecycle.ts";
import { PatchedNodeLifecycleController } from "./nodelifecycle.patched.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 28: K8S NODELIFECYCLE TAINT VS. DISRUPTION RACE");
  console.log("=".repeat(78));

  // PHASE 1: Unpatched race reproduction
  console.log("\n[PHASE 1] Executing Unpatched Taint vs. Full Disruption Race...");
  const unpatched = new UnpatchedNodeLifecycleController();
  unpatched.enqueueTaint();
  assert.strictEqual(unpatched.tainterPop(), true);
  unpatched.handleFullDisruption();
  unpatched.tainterCommit();

  assert.strictEqual(unpatched.disruptionMode, "full_disruption");
  assert.strictEqual(unpatched.nodeTainted, true, "In-flight taint landed despite full_disruption");
  console.log("  -> [VERIFIED FAILURE] Node received NoExecute taint while cluster was in full_disruption.");

  // PHASE 2: Patched fenced taint commit
  console.log("\n[PHASE 2] Executing Disruption-Fenced Taint Verification...");
  const patched = new PatchedNodeLifecycleController();
  patched.enqueueTaint();
  assert.strictEqual(patched.tainterPop(), true);
  patched.handleFullDisruption();
  assert.strictEqual(patched.tainterCommit(), false);

  assert.strictEqual(patched.nodeTainted, false);
  assert.strictEqual(patched.rejectedStaleTaints, 1);
  console.log("  -> [VERIFIED FIX] Fenced taint worker aborted stale NoExecute taint.");

  // PHASE 3: DISTRIB bounded model audit & patch verification
  console.log("\n[PHASE 3] Executing Formal DISTRIB Bounded Model Proof...");
  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");

  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED", "Baseline unpatched race must be BLOCKED");

  const verifyRes = await runVerifyOnConfig(
    configPath,
    ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"],
    42,
  );
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED", "Fenced + idempotent patch must be APPROVED");

  console.log("\n" + "=".repeat(78));
  console.log(" PROVER 28 COMPLETE: DISRUPTION RACE FALSIFIED & FIX VERIFIED");
  console.log("=".repeat(78));
}

run().catch((err) => {
  console.error("PROVER 28 FAILED:", err);
  process.exit(1);
});
