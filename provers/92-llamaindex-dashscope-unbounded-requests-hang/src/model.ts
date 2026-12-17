export function simulateReaderHttp(stalled: boolean, timeoutSec: number | null) {
  if (!stalled) return { status: "ok", elapsedMs: 30 };
  if (timeoutSec === null) return { status: "hung", elapsedMs: Infinity };
  return { status: "bounded_error", elapsedMs: timeoutSec * 1000 };
}
