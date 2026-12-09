# 75 — Maritime (`maritime-sh/maritime-sdk`) Unconditional POST Retry Duplication

- **Target:** `maritime-sh/maritime-sdk` — `python/maritime/_http.py:82, 97-115` (`HttpClient.request`)
- **Bug:** Line 82 sets `retry_safe = idempotent if idempotent is not None else method in ("GET", "DELETE")`, yet:
  1. Line 100 (`HTTPError`) retries `429`/`503` even when `retry_safe` is `False` (`or status in (429, 503)`).
  2. Lines 107-111 (`URLError`, `TimeoutError`, `OSError`) unconditionally retry without checking `retry_safe` or attaching an `Idempotency-Key`.
- **Live Wiretrap Proof:** Pointed unmodified `maritime._http.HttpClient` at `http://127.0.0.1:8080/trap/maritime` and injected post-commit `TCP RST` (`C5_CRASH_AMNESIA`) on `POST /api/agents`. The SDK retried automatically (`idem: null`), creating **2 agents** (`agt-1`, `agt-2`) and triggering `LOST_UPDATE` (`e33`, `e36`, `verdict: "BLOCKED"`) in `distrib-audit`.
- **Fix:** Gate `URLError`/`TimeoutError`/`OSError` and `503` retries on `retry_safe`, or auto-attach an `Idempotency-Key` header for mutating retries.
