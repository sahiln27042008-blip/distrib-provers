# Postmortem: Sim Studio `runHandlerWithRetry` Duplicate `POST` Execution on Retry

## Target
- **Repository:** `simstudioai/sim`
- **Files:**
  - `apps/sim/executor/execution/block-executor.ts:626-689` (`runHandlerWithRetry`)
  - `apps/sim/executor/handlers/api/handler.ts:63-79` (`ApiBlockHandler.execute`)

## Root Cause
When a Sim API/HTTP block has retries enabled, `runHandlerWithRetry` re-invokes `ApiBlockHandler.execute` on transient errors (`isRetryableBlockError(error)`). Unlike the Brex-specific tool helper (`apps/sim/tools/brex/idempotency.ts`), `ApiBlockHandler.execute` forwards `ctx.executionId` and `block.id` inside `_context` but does not derive or attach a deterministic `Idempotency-Key` header on outbound `POST`/`PUT`/`PATCH` requests. A post-commit `TCP RST` or `504` after downstream commits `201` causes the retry loop to re-execute the mutation (`actualWrites: 2`, `expectedWrites: 1`).

## Fix
Derive a deterministic `Idempotency-Key` from `${ctx.executionId}:${block.id}` inside `ApiBlockHandler.execute` (when not already supplied by the user) and attach it on outbound mutating HTTP requests so downstream endpoints deduplicate retries cleanly.
