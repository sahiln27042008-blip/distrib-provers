/**
 * Azure APIM Classic Credential Theft: Prover Test Harness
 */

import assert from 'node:assert'
import { writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { AzureApimClassicUnpatched } from './apim-theft.ts'
import { AzureApimClassicPatched } from './apim-theft.patched.ts'
import { runAuditOnConfig, runVerifyOnConfig } from '../../../packages/distrib-core/src/api.ts'

async function run() {
  console.log('='.repeat(78))
  console.log(' BOUNDED PROVER: AZURE APIM CLASSIC MANAGEMENT-PLANE SECRET THEFT (2026)')
  console.log('='.repeat(78))

  console.log('\n[PHASE 1] Executing Unpatched Azure APIM Classic Exposure Simulation...')
  const unpatched = new AzureApimClassicUnpatched()
  const unpatchedResult = unpatched.runExploit()

  console.log(`  - Targeted Energy Gateways (Equinor / Skagerak): ${unpatchedResult.exposedTenants}`)
  console.log(`  - Extracted Static Named Values / OIDC / Keys: ${unpatchedResult.stolenStaticSecrets}`)
  console.log(`  - Unauthorized Downstream Token Replays: ${unpatchedResult.unauthorizedDownstreamReplays}`)
  console.log(`  - Gateway Security Posture: [ ${unpatchedResult.status} ]`)

  assert.strictEqual(unpatchedResult.status, 'COMPROMISED')
  assert.strictEqual(unpatchedResult.stolenStaticSecrets, 6)
  assert.strictEqual(unpatchedResult.unauthorizedDownstreamReplays, 2)
  console.log('  -> [VERIFIED FAILURE] Management-plane leak exposed static non-expiring secrets.')

  console.log('\n[PHASE 2] Executing Patched Gateway with Private Mgmt Plane & Ephemeral Leases...')
  const patched = new AzureApimClassicPatched()
  const patchedResult = patched.runExploitAttempt()

  console.log(`  - Protected Gateways: ${patchedResult.protectedTenants}`)
  console.log(`  - Blocked Management-Plane Enumeration Attempts: ${patchedResult.blockedManagementPlaneReads}`)
  console.log(`  - Stolen Static Secrets: ${patchedResult.stolenStaticSecrets}`)
  console.log(`  - Replayed External Tokens: ${patchedResult.replayedExternalTokens}`)
  console.log(`  - Gateway Security Posture: [ ${patchedResult.status} ]`)

  assert.strictEqual(patchedResult.status, 'SECURED')
  assert.strictEqual(patchedResult.stolenStaticSecrets, 0)
  assert.strictEqual(patchedResult.replayedExternalTokens, 0)
  console.log('  -> [VERIFIED RESOLUTION] VNet management isolation and 15-min mTLS leases stopped replay.')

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
  console.log(' PROVER 22 RUN COMPLETE: ALL ASSERTIONS PASSED')
  console.log('='.repeat(78))
}

run().catch((err) => {
  console.error('PROVER EXECUTION FAILED:', err)
  process.exit(1)
})
