import assert from "node:assert";
import { resolve } from "node:path";
import { UnfencedLessorCluster, FencedLessorCluster } from "./lessor.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 31: ETCD LESSOR FDATASYNC STEP-DOWN STALE REVOCATION");
  console.log("=".repeat(78));

  const unpatched = new UnfencedLessorCluster();
  unpatched.oldLeaderStartRevoke();
  unpatched.failoverAndRenew();
  unpatched.oldLeaderFinishRevoke();
  assert.strictEqual(unpatched.staleRevoked, true);
  assert.strictEqual(unpatched.leaseAlive, false);
  console.log("  -> [VERIFIED FAILURE] Demoted leader revoked lease already renewed in term 2.");

  const patched = new FencedLessorCluster();
  patched.oldLeaderStartRevoke();
  patched.failoverAndRenew();
  assert.strictEqual(patched.oldLeaderFinishRevoke(), false);
  assert.strictEqual(patched.staleRevoked, false);
  assert.strictEqual(patched.leaseAlive, true);
  console.log("  -> [VERIFIED FIX] Term/demotec fencing rejected stale term-1 revoke.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 31 FAILED:", err); process.exit(1); });
