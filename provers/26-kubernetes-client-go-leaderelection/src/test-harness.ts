/**
 * Bounded Prover 26: kubernetes/client-go Leader Election Split-Brain
 *
 * Executes:
 * 1. Native reproduction of client-side observedTime clock-skew split-brain
 * 2. Native verification of storage-layer monotonic fencing tokens
 * 3. Formal distrib-core bounded model proof (BLOCKED -> APPROVED)
 */

import assert from "node:assert";
import { resolve } from "node:path";
import { UnfencedLeaderElectionCluster } from "./leader-election.ts";
import { FencedLeaderElectionCluster } from "./leader-election.patched.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 26: KUBERNETES CLIENT-GO LEADER ELECTION SPLIT-BRAIN");
  console.log("=".repeat(78));

  // PHASE 1: Unpatched split-brain reproduction
  console.log("\n[PHASE 1] Executing Unfenced LeaderElection Simulation...");
  const unpatched = new UnfencedLeaderElectionCluster(15000, 10000);
  assert.strictEqual(unpatched.tryAcquireOrRenew("c1"), true);
  unpatched.clientGet("c2");
  unpatched.advanceClock("c2", 15001); // c1 stalls; c2 clock advances past LeaseDuration
  assert.strictEqual(unpatched.tryAcquireOrRenew("c2"), true);

  assert.strictEqual(unpatched.isLeading.c1, true, "c1 still believes it is leading");
  assert.strictEqual(unpatched.isLeading.c2, true, "c2 also believes it is leading");

  unpatched.writeDownstream("c2", "epoch-2-write");
  unpatched.writeDownstream("c1", "stale-epoch-1-write");

  assert.strictEqual(unpatched.downstreamWrites.length, 2);
  assert.strictEqual(unpatched.downstreamWrites[1]!.epoch, 1, "Stale epoch-1 write landed after epoch-2");
  console.log("  -> [VERIFIED FAILURE] Both c1 and c2 had isLeading=true; stale epoch-1 write landed.");

  // PHASE 2: Patched monotonic fencing verification
  console.log("\n[PHASE 2] Executing Fenced Storage Boundary Verification...");
  const fenced = new FencedLeaderElectionCluster(15000, 10000);
  assert.strictEqual(fenced.tryAcquireOrRenew("c1"), true);
  fenced.clientGet("c2");
  fenced.advanceClock("c2", 15001);
  assert.strictEqual(fenced.tryAcquireOrRenew("c2"), true);

  assert.strictEqual(fenced.writeDownstream("c2", "epoch-2-write"), true);
  assert.strictEqual(fenced.writeDownstream("c1", "stale-epoch-1-write"), false);
  assert.strictEqual(fenced.rejectedStaleWrites, 1);
  assert.strictEqual(fenced.downstreamWrites.length, 1);
  console.log("  -> [VERIFIED FIX] Fenced store rejected stale epoch-1 write cleanly.");

  // PHASE 3: DISTRIB bounded model audit & patch verification
  console.log("\n[PHASE 3] Executing Formal DISTRIB Bounded Model Proof...");
  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");

  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED", "Baseline unfenced leader election must be BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`, verifyRes.violatedInvariants ?? []);
  assert.strictEqual(verifyRes.verdict, "APPROVED", "Fenced + idempotent patch must be APPROVED");

  console.log("\n" + "=".repeat(78));
  console.log(" PROVER 26 COMPLETE: SPLIT-BRAIN FALSIFIED & FENCING FIX VERIFIED");
  console.log("=".repeat(78));
}

run().catch((err) => {
  console.error("PROVER 26 FAILED:", err);
  process.exit(1);
});
