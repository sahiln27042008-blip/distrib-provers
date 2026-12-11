# Postmortem: `mcp-use` `evals run` Duplicate Suite Start on Post-Commit Retry

## Target
- **Repository:** `mcp-use/mcp-use`
- **File:** `libraries/typescript/packages/cli/src/cloud/evals/start.ts:152-248` (`startSuite`, `findStartedRun`)

## Root Cause
`startSuite` sends `POST` eval suite start requests without an `Idempotency-Key`. When the Cloud server commits the run and returns `201`, but a post-commit `TCP RST`, gateway `504`, or timeout drops the response before the CLI reads it, `startSuite` falls back to polling `api.runs()` (`findStartedRun`). If `runs` lags or returns a transient error during the poll window, `startSuite` retries `api.start()` and creates a second duplicate eval run (`actualRuns: 2`, `expectedRuns: 1`).

## Fix
Generate a deterministic per-invocation `Idempotency-Key` before the `MAX_ATTEMPTS` retry loop in `startSuite` and forward it on every `api.start(...)` attempt so Cloud deduplicates retries atomically.
