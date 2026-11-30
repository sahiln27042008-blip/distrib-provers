import assert from "node:assert";
import { resolve } from "node:path";
import { UnjitteredPeriodicSync, JitteredPeriodicSync } from "./periodic-sync.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 38: TEMPORAL MATCHING PERIODICSYNC PHASE-LOCK");
  console.log("=".repeat(78));

  const unpatched = new UnjitteredPeriodicSync(10);
  const burst1 = unpatched.step(2);
  const burst2 = unpatched.step(2);
  assert.strictEqual(burst1, 10);
  assert.strictEqual(burst2, 10);
  assert.ok(unpatched.rejections > 0);
  console.log(`  -> [VERIFIED FAILURE] Unjittered periodicSync stayed phase-locked (burst=${burst2}, rejections=${unpatched.rejections}).`);

  const patched = new JitteredPeriodicSync(10);
  const jitterBurst = patched.step(2);
  assert.ok(jitterBurst <= 2);
  assert.strictEqual(patched.rejections, 0);
  console.log(`  -> [VERIFIED FIX] Jittered periodicSync desynchronized bursts (maxBurst=${jitterBurst}, rejections=0).`);

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, { seed: 42 });
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], { seed: 42 });
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 38 FAILED:", err); process.exit(1); });
