# Hiverge (`hiverge/hive-cli`) — Unbounded `wait_for_url` Hang

- **Target:** `src/hive_cli/libs/common_tools.py` (`wait_for_url`, lines 62–87) & `src/hive_cli/libs/main.py` (line 102)
- **Fault Classes:** `RESPONSE`, `TIMING`

## Live Wiretrap + Real AI Agent Reproduction (`http://127.0.0.1:8080/trap/hiverge`)
1. Real AI agent (`:3002`) called `wait_for_url(..., timeout=2)`.
2. Wiretrap injected a 21s response stall on `/health` (`frame-44`).
3. Because `requests.get(url)` (`common_tools.py:78`) omits `timeout=`, `wait_for_url` hung past `agent.js`'s 15s `AbortController` (`AbortError: This operation was aborted`) instead of returning `False` in 2s.

## Fix
- Pass `timeout=min(5.0, max(0.1, timeout - (time.time() - start_time)))` to `requests.get(url, ...)`.
- Validate `timeout` in `main.py` line 102 before `float(...)` so missing/invalid `timeout` returns `400` instead of `500`.
