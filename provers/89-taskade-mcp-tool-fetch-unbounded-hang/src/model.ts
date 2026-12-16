export function simulateMcpToolCall(stalled: boolean, timeoutMs: number | null) {
  if (!stalled) return { status: "ok", elapsedMs: 25 };
  if (timeoutMs === null) return { status: "hung", elapsedMs: Infinity };
  return { status: "bounded_error", elapsedMs: timeoutMs };
}
