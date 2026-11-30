import assert from "node:assert";
import { resolve } from "node:path";
import { SingleTokenProbeSemaphore, FullCapacityProbeSemaphore } from "./io-semaphore.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 39: TEMPORAL SHARD IO SEMAPHORE DEADLOCK BLINDNESS");
  console.log("=".repeat(78));

  const unpatched = new SingleTokenProbeSemaphore(10);
  unpatched.acquireAndBlackhole();
  assert.strictEqual(unpatched.wedgedWorkers, 1);
  assert.strictEqual(unpatched.probeDeadlock(), false, "1-token probe missed wedged worker when K=10");
  console.log("  -> [VERIFIED FAILURE] Single-token probe missed wedged worker on K=10 semaphore.");

  const patched = new FullCapacityProbeSemaphore(10);
  patched.acquireAndBlackhole();
  assert.strictEqual(patched.probeDeadlock(), true);
  console.log("  -> [VERIFIED FIX] Full-capacity probe detected wedged worker on K=10 semaphore.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, { seed: 42 });
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], { seed: 42 });
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 39 FAILED:", err); process.exit(1); });
