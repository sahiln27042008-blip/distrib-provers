# Postmortem: Taskade MCP `defaultExecuteToolCall` Unbounded `fetch()` Hang

## Target
- **Repository:** `taskade/mcp`
- **Files:** `packages/server/src/tools.generated.ts:162`, `packages/server/src/tools.v2.generated.ts:162`

## Root Cause
`defaultExecuteToolCall` calls `this.fetch(`${this.baseUrl}${payload.url}`, { method, body, headers })` with no `signal: AbortSignal.timeout(...)`. If the upstream API stalls or drops packets, the MCP tool execution hangs indefinitely.

## Fix
Pass `signal: AbortSignal.timeout(15_000)` (or allow caller `AbortSignal.any`) inside `defaultExecuteToolCall` so stalled MCP tool calls fail fast with a bounded error.
