export function readStatusBuggy(rawResponse: string, stallMs: number): { ok: boolean; error?: string; hungMs: number } {
  // No socket timeout holds self.L for stallMs; empty/truncated recv crashes float("")
  const slice = rawResponse.slice(8);
  const val = Number(slice);
  if (slice === "" || Number.isNaN(val)) {
    return { ok: false, error: `ValueError: could not convert string to float: '${slice}'`, hungMs: stallMs };
  }
  return { ok: true, hungMs: stallMs };
}

export function readStatusFixed(
  rawResponse: string,
  stallMs: number,
  sockTimeoutMs = 2000,
): { ok: boolean; error?: string; hungMs: number } {
  const boundedWait = Math.min(stallMs, sockTimeoutMs);
  if (stallMs > sockTimeoutMs) {
    return { ok: false, error: "socket.timeout", hungMs: boundedWait };
  }
  const slice = rawResponse.slice(8).trim();
  const val = Number(slice);
  if (slice === "" || Number.isNaN(val)) {
    return { ok: false, error: "ProtocolError: truncated/empty frame", hungMs: boundedWait };
  }
  return { ok: true, hungMs: boundedWait };
}
