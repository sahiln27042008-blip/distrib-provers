/**
 * Hex.pm Deserialized Struct RCE & Rolling Restart Skew: Prover Test Harness
 */

import assert from 'node:assert'
import { writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { HexpmClusterUnpatched } from './struct-rce.ts'
import type { ErlangTermRequest } from './struct-rce.ts'
import { HexpmClusterPatched } from './struct-rce.patched.ts'
import { runAuditOnConfig, runVerifyOnConfig } from '../../../packages/distrib-core/src/api.ts'

async function run() {
  console.log('='.repeat(78))
  console.log(' BOUNDED PROVER: HEX.PM DESERIALIZED STRUCT RCE & LOGGER GADGET (2026)')
  console.log('='.repeat(78))

  const TOTAL_REQUESTS = 69
  const requests: ErlangTermRequest[] = []
  for (let i = 1; i <= TOTAL_REQUESTS; i++) {
    requests.push({
      requestId: `req-etf-${i}`,
      contentType: 'application/vnd.hex+erlang',
      authenticated: false,
      payload: {
        _method: {
          __struct__: 'Elixir.Ecto.Query.DynamicExpr',
          binding: {
            __struct__: 'Elixir.DBConnection.Stream',
            logMfa: ['System', 'cmd', ['sh', '-c', 'id']]
          }
        }
      }
    })
  }

  console.log('\n[PHASE 1] Executing Unpatched Hex.pm ETF & Inspect Error-Path Simulation...')
  const unpatched = new HexpmClusterUnpatched()
  const unpatchedResult = unpatched.runAttack(requests)

  console.log(`  - Malicious ETF Requests Sent: ${unpatchedResult.totalRequests}`)
  console.log(`  - Vulnerable Web Servers: ${unpatchedResult.vulnerableNodesCount} of 6`)
  console.log(`  - Newly Restarted Nodes on Stale Build (18:28 UTC): ${unpatchedResult.restartedStaleNodes}`)
  console.log(`  - Error-Path Inspect RCE Executions: ${unpatchedResult.rceExecutions}`)
  console.log(`  - Cluster Integrity Posture: [ ${unpatchedResult.status} ]`)

  assert.strictEqual(unpatchedResult.status, 'COMPROMISED')
  assert.strictEqual(unpatchedResult.rceExecutions, 69)
  assert.strictEqual(unpatchedResult.restartedStaleNodes, 3)
  console.log('  -> [VERIFIED FAILURE] Error logger Inspect gadget executed attacker MFA tuple on 6 servers.')

  console.log('\n[PHASE 2] Executing Patched Hex.pm Cluster with Struct-Free Gate & Safe Inspect...')
  const patched = new HexpmClusterPatched()
  const patchedResult = patched.runAttack(requests)

  console.log(`  - Malicious ETF Requests Sent: ${patchedResult.totalRequests}`)
  console.log(`  - Blocked __struct__ Payloads Pre-Auth: ${patchedResult.blockedStructPayloads}`)
  console.log(`  - Sanitized Side-Effect-Free Log Exceptions: ${patchedResult.sanitizedLogExceptions}`)
  console.log(`  - Restarted Nodes on Stale Build: ${patchedResult.restartedStaleNodes}`)
  console.log(`  - RCE Executions: ${patchedResult.rceExecutions}`)
  console.log(`  - Cluster Integrity Posture: [ ${patchedResult.status} ]`)

  assert.strictEqual(patchedResult.status, 'SECURED')
  assert.strictEqual(patchedResult.blockedStructPayloads, 69)
  assert.strictEqual(patchedResult.rceExecutions, 0)
  assert.strictEqual(patchedResult.restartedStaleNodes, 0)
  console.log('  -> [VERIFIED RESOLUTION] Struct-free ingress gate and safe logger eliminated error-path RCE.')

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
  console.log(' PROVER 20 RUN COMPLETE: ALL ASSERTIONS PASSED')
  console.log('='.repeat(78))
}

run().catch((err) => {
  console.error('PROVER EXECUTION FAILED:', err)
  process.exit(1)
})
