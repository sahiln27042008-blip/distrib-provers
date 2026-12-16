export function simulateNodewatch(stalled: boolean, timeoutMs: number | null) {
  if (!stalled) return { status: "ok", elapsedMs: 20 };
  if (timeoutMs === null) return { status: "hung", elapsedMs: Infinity };
  return { status: "bounded_error", elapsedMs: timeoutMs };
}
