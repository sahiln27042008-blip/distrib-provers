# OOAK (`ThomAub/clickhouse_mcp_server`) — Event-Loop Freeze & 503 Crash

- **Target:** `ThomAub/clickhouse_mcp_server` (`clickhouse_mcp_server/server.py` lines 54–160)
- **Fault Classes:** `RESPONSE`, `SATURATE`

## Root Cause
1. `list_resources`, `read_resource`, and `call_tool` are `async def` MCP handlers that call synchronous `client.query(...)` directly on the asyncio event loop (`server.py` lines 66, 79, 108, 113, 160). A single slow ClickHouse query stalls the entire MCP server, including `list_tools()`.
2. `list_resources()` (`server.py` lines 54–92) has no `try/except` around `client.query`, so a transient `503` crashes the handler with an unhandled exception.

## Fix
- Offload `client.query(...)` via `asyncio.to_thread` with a bounded query timeout.
- Wrap `list_resources()` queries in `try/except` to return a structured MCP error.
