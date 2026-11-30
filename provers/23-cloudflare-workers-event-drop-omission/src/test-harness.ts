/**
 * Cloudflare Magic Transit & Workers Event-Drop Degradation: Prover Test Harness
 */

import assert from 'node:assert'
import { writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { WorkersEventBusUnpatched } from './event-drop.ts'
import { WorkersEventBusPatched } from './event-drop.patched.ts'
import { runAuditOnConfig, runVerifyOnConfig } from '../../../packages/distrib-core/src/api.ts'

async function run() {
  console.log('='.repeat(78))
  console.log(' BOUNDED PROVER: CLOUDFLARE WORKERS EVENT-DROP & API INCONSISTENCY (2026)')
  console.log('='.repeat(78))

  console.log('\n[PHASE 1] Executing Unpatched Workers Control-Plane & Event-Drop Simulation...')
  const unpatched = new WorkersEventBusUnpatched()
  const unpatchedResult = unpatched.runWorkload(300)

  console.log(`  - Total Worker Mutations: ${unpatchedResult.totalMutations}`)
  console.log(`  - Inconsistent / Delayed API Reads: ${unpatchedResult.delayedOrInconsistentReads}`)
  console.log(`  - Silently Dropped Event Subscriptions: ${unpatchedResult.silentlyDroppedEvents}`)
  console.log(`  - Stale Downstream Orchestrators: ${unpatchedResult.staleDownstreamDeployments}`)
  console.log(`  - Control-Plane Posture: [ ${unpatchedResult.status} ]`)

  assert.strictEqual(unpatchedResult.status, 'DESYNCHRONIZED')
  assert.strictEqual(unpatchedResult.silentlyDroppedEvents, 300)
  assert.strictEqual(unpatchedResult.staleDownstreamDeployments, 300)
  console.log('  -> [VERIFIED FAILURE] Silent webhook omission and stale reads desynchronized 100% of orchestrators.')

  console.log('\n[PHASE 2] Executing Patched Reconciler with Monotonic Epoch Polling...')
  const patched = new WorkersEventBusPatched()
  const patchedResult = patched.runWorkload(300)

  console.log(`  - Total Worker Mutations: ${patchedResult.totalMutations}`)
  console.log(`  - Stale Reads Rejected by Epoch Gate: ${patchedResult.staleReadsRejectedByEpoch}`)
  console.log(`  - Dropped Events Reconciled via Polling: ${patchedResult.droppedEventsRecoveredByPoll}`)
  console.log(`  - Stale Downstream Deployments: ${patchedResult.staleDownstreamDeployments}`)
  console.log(`  - Control-Plane Posture: [ ${patchedResult.status} ]`)

  assert.strictEqual(patchedResult.status, 'RECONCILED')
  assert.strictEqual(patchedResult.staleDownstreamDeployments, 0)
  assert.strictEqual(patchedResult.droppedEventsRecoveredByPoll, 300)
  console.log('  -> [VERIFIED RESOLUTION] Monotonic epoch polling recovered 100% of dropped event notifications.')

  console.log('\n[PHASE 3] Running Formal Bounded State-Space Verification...')
  const configPath = resolve(import.meta.dirname, '../baseline.config.json')
  const auditResult = await runAuditOnConfig(configPath, { seed: 42817 })
  console.log(`  - Baseline Audit Verdict: [ GATE: ${auditResult.verdict} ] (Evaluations: ${auditResult.evaluationsCount ?? 0}, Duration: ${(auditResult.durationMs ?? 0).toFixed(2)}ms)`)
  assert.strictEqual(auditResult.verdict, 'BLOCKED')

  const verifyResult = await runVerifyOnConfig(configPath, [
    'enforce_idempotency', 'zero_hold_lease', 'fencing_token_enabled', 'shed_at_threshold'
  ], { seed: 42817 })
  console.log(`  - Hardened Verify Verdict: [ GATE: ${verifyResult.verdict} ] (Evaluations: ${verifyResult.evaluationsCount ?? 0}, Duration: ${(verifyResult.durationMs ?? 0).toFixed(2)}ms)`)
  console.log(`  - Invariant Status: ${verifyResult.status}`)
  assert.strictEqual(verifyResult.verdict, 'APPROVED')
  assert.strictEqual(verifyResult.status, 'NO_FAILURE_WITHIN_BOUND')

  writeFileSync(resolve(import.meta.dirname, '../audit.json'), JSON.stringify(auditResult, null, 2))
  writeFileSync(resolve(import.meta.dirname, '../verify.json'), JSON.stringify(verifyResult, null, 2))
  console.log('  -> [VERIFIED FORMAL PROOF] Formal state-space gate passed with zero invariant violations.')

  console.log('\n' + '='.repeat(78))
  console.log(' PROVER 23 RUN COMPLETE: ALL ASSERTIONS PASSED')
  console.log('='.repeat(78))
}

run().catch((err) => {
  console.error('PROVER EXECUTION FAILED:', err)
  process.exit(1)
})
