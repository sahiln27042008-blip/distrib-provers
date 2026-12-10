# 76 — Inngest Step-Memoization Post-Commit `TCP RST` Duplication

- **Target:** `inngest/inngest` (`pkg/execution/driver/httpdriver/httpdriver.go:365-378`, `pkg/execution/executor/executor.go:2311-2342`) & `inngest/inngest-js` (`InngestCommHandler.ts:1958-1977`)
- **Bug:** A step's output is memoized only after the Executor receives HTTP `206` (`step-ran`) and calls `HandleGeneratorResponse`. If the worker's `step.run` commits a downstream `POST` mutation (`201`) and a `TCP RST` / drop hits the `206` response back to the Executor, `httpdriver.do` receives `resp == nil`, leaves the step unmemoized, and retries the webhook—duplicating the side effect.
- **Live Proof:** Intercepted `POST /api/inngest [RESP] (206)` with `TCP RST` -> Inngest retried and executed `POST /charges` (`totalCharges: 2`) and `POST /audit/events` (`totalLogs: 2`) twice.
- **Fix:** Propagate a deterministic `Idempotency-Key` (`${runId}:${stepId}`) on downstream mutations inside `step.run`, and enforce server-side idempotency deduplication.
