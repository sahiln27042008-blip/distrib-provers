# Postmortem: Klavis AI Coinbase MCP Server Unbounded `aiohttp.ClientSession` Timeout

- **Target:** `Klavis-AI/klavis` (`mcp_servers/coinbase/tools/base.py:176-180`)
- **Defect:** `make_coinbase_request` instantiates `aiohttp.ClientSession(headers=headers)` without `timeout=aiohttp.ClientTimeout(...)`, falling back to aiohttp's 300-second (5-minute) default total timeout on Coinbase financial API calls.
- **Live Fault Injection:** Under a stalled downstream endpoint, an unbounded client stalled past `3000ms` (`STALLED_PAST_3000MS`, `elapsedUnbounded: 3014ms`), whereas a bounded 1500ms timeout failed fast (`TimeoutError`, `elapsedBounded: 1511ms`).
- **Fix:** Pass `timeout=aiohttp.ClientTimeout(total=30, connect=10)` to `aiohttp.ClientSession`.
