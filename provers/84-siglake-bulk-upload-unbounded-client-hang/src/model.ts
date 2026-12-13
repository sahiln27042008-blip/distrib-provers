export function simulateBulkUpload(
  socketStalled: boolean,
  clientTimeoutMs: number | null,
): { status: "ok" | "bounded_error" | "hung"; elapsedMs: number } {
  if (!socketStalled) return { status: "ok", elapsedMs: 40 };
  if (clientTimeoutMs === null) return { status: "hung", elapsedMs: Infinity };
  return { status: "bounded_error", elapsedMs: clientTimeoutMs };
}
