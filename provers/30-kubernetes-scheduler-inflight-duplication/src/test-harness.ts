import assert from "node:assert";
import { resolve } from "node:path";
import { UnpatchedSchedulerQueue, PatchedSchedulerQueue } from "./scheduler.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 30: K8S SCHEDULER IN-FLIGHT VS. ACTIVEQ DUPLICATION");
  console.log("=".repeat(78));

  // PHASE 1: Unpatched duplicate bind reproduction
  const unpatched = new UnpatchedSchedulerQueue();
  assert.strictEqual(unpatched.startBinding(), true);
  assert.strictEqual(unpatched.concurrentRequeue(), true);
  assert.strictEqual(unpatched.duplicateSchedule(), true);
  assert.strictEqual(unpatched.bindingCount, 2, "Pod was bound twice while in flight");
  console.log("  -> [VERIFIED FAILURE] Pod entered activeQ while binding was in flight (bindingCount=2).");

  // PHASE 2: Patched inFlightPods guard
  const patched = new PatchedSchedulerQueue();
  assert.strictEqual(patched.startBinding(), true);
  assert.strictEqual(patched.concurrentRequeue(), false);
  patched.finishBinding();
  assert.strictEqual(patched.bindingCount, 1);
  console.log("  -> [VERIFIED FIX] inFlightPods guard blocked concurrent re-queue (bindingCount=1).");

  // PHASE 3: DISTRIB bounded model audit & patch verification
  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(
    configPath,
    ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"],
    42,
  );
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");

  console.log("=".repeat(78));
  console.log(" PROVER 30 COMPLETE: IN-FLIGHT DUPLICATION FALSIFIED & FIX VERIFIED");
  console.log("=".repeat(78));
}

run().catch((err) => {
  console.error("PROVER 30 FAILED:", err);
  process.exit(1);
});
