# Rival Security (`RivalSecurity/sastbench`) — Unretried 503 Trajectory Abort

- **Target:** `agents/simple_react_agent/analyzer.py` (`retrying_call`, lines 672–700)
- **Fault Classes:** `RESPONSE`

## Live Wiretrap + Real AI Agent Reproduction (`http://127.0.0.1:8080/trap/rival`)
1. Real AI agent (`:3002`) triggered `POST /analyze` (`sastbench_retrying_call`).
2. Wiretrap injected `503 Service Unavailable` on `/v1/chat/completions` (`frame-3`).
3. `retrying_call` only checks rate-limit indicators (`429`, `rate limit`, `too many requests`, `quota exceeded`), so it aborted on attempt 1 (`HTTP 500`, `LLM API error 503`) with zero retries.

## Fix
- Include `502`, `503`, `504`, `timeout`, and transient connection errors in `retrying_call`'s retryable check.
