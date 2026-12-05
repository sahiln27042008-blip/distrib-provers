export interface ServerState {
  eventLoopBlockedMs: number;
  listToolsLatencyMs: number;
  listResourcesCrashed: boolean;
}

export function simulateBuggyMcp(queryLatencyMs: number, upstreamStatus: number): ServerState {
  // Synchronous client.query() inside async def blocks the single asyncio event loop
  const eventLoopBlockedMs = queryLatencyMs;
  const listToolsLatencyMs = queryLatencyMs;
  // list_resources() lacks try/except around client.query()
  const listResourcesCrashed = upstreamStatus >= 500;
  return { eventLoopBlockedMs, listToolsLatencyMs, listResourcesCrashed };
}

export function simulateFixedMcp(
  queryLatencyMs: number,
  upstreamStatus: number,
  timeoutMs = 5000,
): ServerState {
  // asyncio.to_thread() offloads blocking I/O; event loop stays free for list_tools()
  const boundedLatency = Math.min(queryLatencyMs, timeoutMs);
  const eventLoopBlockedMs = 0;
  const listToolsLatencyMs = 5;
  // try/except in list_resources() returns graceful MCP error instead of crashing
  const listResourcesCrashed = false;
  void boundedLatency;
  void upstreamStatus;
  return { eventLoopBlockedMs, listToolsLatencyMs, listResourcesCrashed };
}
