import assert from "node:assert";
import { resolve } from "node:path";
import { UnboundedTransferQueue, BoundedTransferQueue } from "./transfer-watermark.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 37: TEMPORAL TRANSFER QUEUE WATERMARK SKIP");
  console.log("=".repeat(78));

  const unpatched = new UnboundedTransferQueue();
  unpatched.reloadShardAndAdvance(3);
  assert.strictEqual(unpatched.scanNextBatch().length, 0, "Undispatched tasks 1 and 2 were permanently skipped");
  console.log("  -> [VERIFIED FAILURE] exclusiveReaderHighWatermark=3 skipped undispatched tasks [1,2].");

  const patched = new BoundedTransferQueue();
  patched.reloadShardAndAdvance(3);
  assert.deepStrictEqual(patched.scanNextBatch(), [1, 2]);
  console.log("  -> [VERIFIED FIX] Bounded watermark clamped at minPending=1, preserving undispatched tasks.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, { seed: 42 });
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], { seed: 42 });
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 37 FAILED:", err); process.exit(1); });
