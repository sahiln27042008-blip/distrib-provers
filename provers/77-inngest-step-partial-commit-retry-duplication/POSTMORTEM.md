# 77 — Inngest Multi-Mutation `step.run` Partial-Commit Duplication

- **Target:** Compound `step.run` containing multiple HTTP mutations (`POST /charges` followed by `POST /audit/events`)
- **Bug (`comb-d2-1303`):** When `POST /charges` commits `201` and a subsequent `POST /audit/events` inside the same `step.run` fails with `503` (combined with delayed `POST /api/inngest [RESP]`), the step throws and Inngest retries the entire `step.run`, silently double-charging `POST /charges` (`actualCharges: 2`).
- **Fix:** Isolate each external mutation in its own memoized `step.run(...)` boundary and attach a deterministic `Idempotency-Key` (`${runId}:${stepId}`).
