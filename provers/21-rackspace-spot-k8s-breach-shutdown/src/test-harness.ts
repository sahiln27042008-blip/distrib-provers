/**
 * Rackspace Spot Multi-Tenant Kubernetes Breach & Forced Shutdown: Prover Test Harness
 */

import assert from 'node:assert'
import { writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { RackspaceSpotUnpatched } from './k8s-breach.ts'
import { RackspaceSpotPatched } from './k8s-breach.patched.ts'
import { runAuditOnConfig, runVerifyOnConfig } from '../../../packages/distrib-core/src/api.ts'

async function run() {
  console.log('='.repeat(78))
  console.log(' BOUNDED PROVER: RACKSPACE SPOT MULTI-TENANT K8S SECRET BREACH (2026)')
  console.log('='.repeat(78))

  console.log('\n[PHASE 1] Executing Unpatched Multi-Tenant Spot Control-Plane Simulation...')
  const unpatched = new RackspaceSpotUnpatched(40)
  const unpatchedResult = unpatched.executeBreach(true)

  console.log(`  - Total Customer Tenants: ${unpatchedResult.totalTenants}`)
  console.log(`  - Compromised Tenants via Cross-Tenant Read: ${unpatchedResult.compromisedTenants}`)
  console.log(`  - Exposed Secrets (kubeconfigs/TLS/DB/OAuth): ${unpatchedResult.stolenSecretsCount}`)
  console.log(`  - Rogue Pods Deployed: ${unpatchedResult.roguePodsCount}`)
  console.log(`  - Detection Gap: ${unpatchedResult.detectionDelayHours} hours`)
  console.log(`  - Permanent Platform Shutdown Triggered: ${unpatchedResult.platformShutdownTriggered}`)
  console.log(`  - Control-Plane Posture: [ ${unpatchedResult.status} ]`)

  assert.strictEqual(unpatchedResult.status, 'COMPROMISED_SHUTDOWN')
  assert.strictEqual(unpatchedResult.compromisedTenants, 40)
  assert.strictEqual(unpatchedResult.stolenSecretsCount, 160)
  console.log('  -> [VERIFIED FAILURE] Single compromised admin credential leaked 160 cross-tenant secrets.')

  console.log('\n[PHASE 2] Executing Patched Control Plane with Tenant KMS & Evacuation Gate...')
  const patched = new RackspaceSpotPatched()
  const patchedResult = patched.executeBreachWithIsolation(true)

  console.log(`  - Total Customer Tenants: ${patchedResult.totalTenants}`)
  console.log(`  - Compromised Tenants: ${patchedResult.compromisedTenants}`)
  console.log(`  - Blocked Cross-Tenant Secret Reads: ${patchedResult.blockedCrossTenantReads}`)
  console.log(`  - Stolen Secrets: ${patchedResult.stolenSecretsCount}`)
  console.log(`  - Workloads Evacuated Cleanly Within 14-Day SLA: ${patchedResult.evacuatedTenantsWithinSla} of 40`)
  console.log(`  - Control-Plane Posture: [ ${patchedResult.status} ]`)

  assert.strictEqual(patchedResult.status, 'ISOLATED_SECURED')
  assert.strictEqual(patchedResult.stolenSecretsCount, 0)
  assert.strictEqual(patchedResult.blockedCrossTenantReads, 160)
  assert.strictEqual(patchedResult.evacuatedTenantsWithinSla, 40)
  console.log('  -> [VERIFIED RESOLUTION] Tenant-isolated KMS and RBAC contained breach; evacuation gate verified.')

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
  console.log(' PROVER 21 RUN COMPLETE: ALL ASSERTIONS PASSED')
  console.log('='.repeat(78))
}

run().catch((err) => {
  console.error('PROVER EXECUTION FAILED:', err)
  process.exit(1)
})
