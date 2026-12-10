# 79 — Mastra `DefaultExecutionEngine` Step Retry Post-Commit Duplication

- **Target:** `mastra-ai/mastra` — `packages/core/src/workflows/default.ts:562-586` (`executeStep`)
- **Bug:** `DefaultExecutionEngine` retries failed step executions up to `retries` times (`for (let i = 0; i < params.retries + 1; i++)`) without propagating a step-scoped `Idempotency-Key` (`${runId}:${stepId}`). When a downstream `POST /refunds` commits `201` and a `TCP RST` / `503` hits the response path, the retry executes `POST /refunds` a second time (`actualRefunds: 2`, `resumeStatus: "success"`).
- **Fix:** Propagate a deterministic `Idempotency-Key` (`${runId}:${stepId}`) in workflow step context/fetch helpers and enforce server-side idempotency deduplication.
