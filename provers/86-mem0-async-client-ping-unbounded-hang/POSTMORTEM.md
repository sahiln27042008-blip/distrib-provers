# Postmortem: Mem0 `AsyncMemoryClient._validate_api_key` Unbounded Synchronous `requests.get` Hang

## Target
- **Repository:** `mem0ai/mem0`
- **File:** `mem0/client/main.py:1355-1365` (`AsyncMemoryClient._validate_api_key`)

## Root Cause
While `MemoryClient._validate_api_key` (`mem0/client/main.py:301`) uses `self.client.get("/v1/ping/", ...)` backed by `httpx.Client(timeout=300)`, `AsyncMemoryClient._validate_api_key` (`mem0/client/main.py:1359`) calls synchronous `requests.get(f"{self.host}/v1/ping/", ...)` with **no `timeout=` argument** (`timeout=None`). On a stalled socket or half-open proxy, `AsyncMemoryClient(...)` blocks the Python process and event loop indefinitely.

## Fix
Pass an explicit `timeout=10` (or reuse a bounded `httpx.Client(timeout=10)` / async validation) in `AsyncMemoryClient._validate_api_key` so stalled `/v1/ping/` calls fail fast with a bounded timeout error.
