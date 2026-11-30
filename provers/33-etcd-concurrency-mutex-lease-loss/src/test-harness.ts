import assert from "node:assert";
import { resolve } from "node:path";
import { UnfencedEtcdMutex, FencedEtcdMutex } from "./mutex.ts";
import { runAuditOnConfig, runVerifyOnConfig } from "../../../packages/distrib-core/src/api.ts";

async function run() {
  console.log("=".repeat(78));
  console.log(" BOUNDED PROVER 33: ETCD CONCURRENCY MUTEX SESSION LEASE LOSS");
  console.log("=".repeat(78));

  const unpatched = new UnfencedEtcdMutex();
  assert.strictEqual(unpatched.acquire("c1"), true);
  unpatched.expireSession("c1");
  assert.strictEqual(unpatched.acquire("c2"), true);
  assert.strictEqual(unpatched.inCriticalSection.c1, true);
  assert.strictEqual(unpatched.inCriticalSection.c2, true);
  console.log("  -> [VERIFIED FAILURE] Both c1 and c2 entered critical section after c1 lease expired.");

  const patched = new FencedEtcdMutex();
  assert.strictEqual(patched.acquire("c1"), true);
  patched.expireSession("c1");
  assert.strictEqual(patched.acquire("c2"), true);
  assert.strictEqual(patched.writeWithIsOwnerTxn("c2"), true);
  assert.strictEqual(patched.writeWithIsOwnerTxn("c1"), false);
  assert.strictEqual(patched.rejectedStaleWrites, 1);
  console.log("  -> [VERIFIED FIX] Txn CreateRevision fencing (IsOwner) rejected stale c1 write.");

  const configPath = resolve(import.meta.dirname, "..", "baseline.config.json");
  const auditRes = await runAuditOnConfig(configPath, 42);
  console.log(`  - Baseline Audit Verdict: ${auditRes.verdict}`);
  assert.strictEqual(auditRes.verdict, "BLOCKED");

  const verifyRes = await runVerifyOnConfig(configPath, ["enforce_idempotency", "fencing_token_enabled", "zero_hold_lease", "shed_at_threshold"], 42);
  console.log(`  - Patched Verify Verdict: ${verifyRes.verdict}`);
  assert.strictEqual(verifyRes.verdict, "APPROVED");
}

run().catch((err) => { console.error("PROVER 33 FAILED:", err); process.exit(1); });
