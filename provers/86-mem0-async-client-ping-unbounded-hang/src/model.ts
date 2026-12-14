export function simulateAsyncClientInit(
  pingStalled: boolean,
  timeoutSec: number | null,
): { status: "ok" | "bounded_error" | "hung"; elapsedMs: number } {
  if (!pingStalled) return { status: "ok", elapsedMs: 30 };
  if (timeoutSec === null) return { status: "hung", elapsedMs: Infinity };
  return { status: "bounded_error", elapsedMs: timeoutSec * 1000 };
}
