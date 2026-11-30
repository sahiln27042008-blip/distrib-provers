import assert from "node:assert";
import { resolve } from "node:path";
import { UnboundedBudgetExecutable, ExpectedRetryExecutable } from "./timeout-dlq.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 40: TEMPORAL WORKFLOWTASKTIMEOUT DLQ ERROR BUDGET");
  console.log("=".repeat(78));

  const unpatched = new UnboundedBudgetExecutable(70);
  for (let i = 0; i < 70; i++) {
    unpatched.handleUnavailableError();
  }
  assert.strictEqual(unpatched.inDLQ, true);
  assert.strictEqual(unpatched.onDBRecoveredExecute(), false);
  console.log("  -> [VERIFIED FAILURE] 70 Unavailable errors exhausted budget into terminal DLQ; task stayed dead after DB recovery.");

  const patched = new ExpectedRetryExecutable();
  for (let i = 0; i < 70; i++) {
    patched.handleUnavailableError();
  }
  assert.strictEqual(patched.inDLQ, false);
  assert.strictEqual(patched.onDBRecoveredExecute(), true);
  console.log("  -> [VERIFIED FIX] Classifying Unavailable as expected retryable error preserved timeout execution after DB recovery.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, { seed: 42 });
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], { seed: 42 });
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 40 FAILED:", err); process.exit(1); });
