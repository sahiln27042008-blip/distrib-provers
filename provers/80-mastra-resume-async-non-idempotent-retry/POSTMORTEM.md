# 80 — Mastra `POST /workflows/:workflowId/resume-async` Non-Idempotent Retry (`500`)

- **Target:** `mastra-ai/mastra` — `packages/server/src/server/handlers/workflows.ts:910-961` (`RESUME_ASYNC_WORKFLOW_ROUTE`)
- **Bug:** `RunFence` prevents duplicate execution on concurrent resumes (`actualRefunds: 1`), **but** if the `200` HTTP response from `resume-async` is dropped on the wire (`TCP RST`) and the client/webhook retries `POST /workflows/:workflowId/resume-async?runId=...`, Mastra throws HTTP `500` (`WORKFLOW_RUN_NOT_SUSPENDED`, `status: "success"`) instead of returning the completed snapshot idempotently.
- **Fix:** Check `run.status === 'success'` (and/or `Idempotency-Key`) in `RESUME_ASYNC_WORKFLOW_ROUTE` before calling `_run.resume(...)` and return HTTP `200` with the stored run result.
