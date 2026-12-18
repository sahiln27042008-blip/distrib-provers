# Postmortem: Restate Agent `noRedirectFetch` Unbounded MCP Call Hang

- **Target:** `restatedev/agent` (`packages/libs/core/src/session/mcp-tools.ts:479-484`)
- **Defect:** `createTransport` passes `noRedirectFetch` to `StreamableHTTPClientTransport`, which calls `fetch(input, {...init, redirect: "error"})` without attaching a default `AbortSignal.timeout(...)` when `init?.signal` is unset.
- **Live Fault Injection:** Under a stalled downstream MCP endpoint, the unbounded `fetch` stalled past `3000ms` (`STALLED_PAST_3000MS`, `elapsedUnbounded: 3014ms`), whereas adding `AbortSignal.timeout(1500)` failed fast with `TimeoutError` (`elapsedBounded: 1511ms`).
- **Fix:** Combine `init?.signal` with `AbortSignal.timeout(...)` via `AbortSignal.any(...)` inside `noRedirectFetch`.
