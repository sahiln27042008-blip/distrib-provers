export interface FetchResult {
  status: "ok" | "fallback_ok" | "bounded_error" | "hung";
  elapsedMs: number;
}

export function simulateContextFetch(
  activityStalled: boolean,
  clientTimeoutMs: number | null,
): FetchResult {
  if (!activityStalled) {
    return { status: "ok", elapsedMs: 25 };
  }
  if (clientTimeoutMs === null) {
    return { status: "hung", elapsedMs: Infinity };
  }
  return { status: "fallback_ok", elapsedMs: clientTimeoutMs + 30 };
}
