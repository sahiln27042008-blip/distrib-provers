# Postmortem: AgentJam `stripe.ts` Unbounded `fetch()` Hang

## Target
- **Repository:** `AgentJams/agentjam`
- **File:** `sdk/packages/js/src/stripe.ts:62-68`

## Root Cause
`stripe.ts:62` calls `fetch(`${API_URL}${path}`, { method: "POST", headers: ... })` with no `signal: AbortSignal.timeout(...)` and no `Idempotency-Key`. On a stalled socket or half-open proxy, the paid Stripe proxy request hangs indefinitely.

## Fix
Pass `signal: AbortSignal.timeout(15_000)` (and forward an `Idempotency-Key` header) on the `fetch()` call so stalled requests abort cleanly.
