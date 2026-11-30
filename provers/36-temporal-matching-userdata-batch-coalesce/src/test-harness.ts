import assert from "node:assert";
import { resolve } from "node:path";
import { UnfencedUserDataBatcher, FencedUserDataBatcher } from "./userdata-batcher.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 36: TEMPORAL MATCHING USERDATA BATCH COALESCING");
  console.log("=".repeat(78));

  const unpatched = new UnfencedUserDataBatcher();
  unpatched.enqueue("tq-root", "m1-data");
  unpatched.enqueue("tq-root", "m2-data"); // Overwrites m1-data in updatesMap
  unpatched.flushAndSharedAck("tq-root", ["m1", "m2"]);
  assert.strictEqual(unpatched.persistedVal, "m2-data");
  const staleCasOk = unpatched.casWrite("m1", "m1-overwrite");
  assert.strictEqual(staleCasOk, true, "Stale m1 cache at same version overwrote m2-data");
  console.log("  -> [VERIFIED FAILURE] Keyed batcher dropped m1-data, acked nil, and allowed stale CAS overwrite.");

  const patched = new FencedUserDataBatcher();
  assert.strictEqual(patched.enqueue("tq-root", "m1", "m1-data"), true);
  assert.strictEqual(patched.enqueue("tq-root", "m2", "m2-data"), false);
  const ackedCaller = patched.flush("tq-root");
  assert.strictEqual(ackedCaller, "m1");
  assert.strictEqual(patched.persistedVal, "m1-data");
  console.log("  -> [VERIFIED FIX] Fenced batcher prevented silent overwrite and false nil ack.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, { seed: 42 });
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], { seed: 42 });
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 36 FAILED:", err); process.exit(1); });
