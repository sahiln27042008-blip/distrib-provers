# 78 — Exa Labs (`exa-labs/exa-mcp-server`) Duplicate Deep Research Job on `503` Retry

- **Target:** `exa-labs/exa-mcp-server` — `src/tools/deepResearchStart.ts:62-70` & `src/utils/errorHandler.ts:21, 52-58`
- **Bug:** `deep_researcher_start` wraps a non-idempotent billable `POST /research/v1` inside `retryWithBackoff`, which retries on `[500, 502, 503, 504]` up to 2 times without attaching an `Idempotency-Key` header.
- **Live Wiretrap Proof:** Ran unmodified `dist/stdio.cjs` (`ENABLED_TOOLS=deep_researcher_start`) against `EXA_API_BASE_URL=http://127.0.0.1:8080/trap/exa-api` and injected post-commit `503` on `POST /research/v1 [RESP]`. `retryWithBackoff` re-POSTed without an `Idempotency-Key` (`idemKey: null`), creating **2 jobs** (`res-1` orphaned, `res-2` returned to the MCP client).
- **Fix:** Attach a per-invocation `Idempotency-Key` in `deepResearchStart.ts` (and enforce deduplication on `/research/v1`), or exclude non-idempotent `POST` creation from blind `retryWithBackoff` on `502`/`503`/`504`.
