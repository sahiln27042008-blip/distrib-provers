# Postmortem: Composio Trigger Listener Unbounded `fetch` Hang

- **Target:** `ComposioHQ/composio` (`ts/packages/cli/src/commands/triggers/commands/triggers.listen.cmd.ts:333-343`)
- **Defect:** Trigger forwarding calls `await fetch(forwardUrl, { method: 'POST', headers: ..., body: payloadForForwarding })` without `signal: AbortSignal.timeout(...)`, allowing a stalled downstream webhook receiver to hang the forwarder indefinitely.
- **Live Fault Injection:** Under a stalled downstream webhook receiver, the unbounded `fetch` stalled past `3000ms` (`STALLED_PAST_3000MS`, `elapsedUnbounded: 3014ms`), whereas adding `AbortSignal.timeout(1500)` failed fast with `TimeoutError` (`elapsedBounded: 1511ms`).
- **Fix:** Add `signal: AbortSignal.timeout(15_000)` to the `fetch(forwardUrl, ...)` call.
