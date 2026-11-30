import assert from "node:assert";
import { resolve } from "node:path";
import { UnfencedRaftReadyLoop, PersistedRaftReadyLoop } from "./raft-ready.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 35: ETCD-IO/RAFT HARDSTATE PERSISTENCE VS SEND RACE");
  console.log("=".repeat(78));

  const unpatched = new UnfencedRaftReadyLoop();
  unpatched.voteAndSendBeforePersist("n1", "n1");
  unpatched.voteAndSendBeforePersist("n2", "n1");
  unpatched.crashAndRecover("n2"); // n2 forgets it voted for n1!
  unpatched.voteAndSendBeforePersist("n2", "n2");
  unpatched.voteAndSendBeforePersist("n3", "n2");
  unpatched.tryBecomeLeader("n1");
  unpatched.tryBecomeLeader("n2");
  assert.strictEqual(unpatched.leaders.size, 2, "Double voting violated ElectionSafety");
  console.log("  -> [VERIFIED FAILURE] Crash before PersistHardState caused 2 leaders in same term.");

  const patched = new PersistedRaftReadyLoop();
  patched.voteAndSendBeforePersist("n1", "n1");
  patched.voteAndSendBeforePersist("n2", "n1");
  patched.crashAndRecover("n2"); // n2 retains vote for n1 from disk
  assert.strictEqual(patched.voteAndSendBeforePersist("n2", "n2"), false);
  patched.tryBecomeLeader("n1");
  patched.tryBecomeLeader("n2");
  assert.strictEqual(patched.leaders.size, 1);
  console.log("  -> [VERIFIED FIX] PersistHardState before SendMessages preserved ElectionSafety.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 35 FAILED:", err); process.exit(1); });
