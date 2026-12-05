export interface BandDownloadResult {
  bandCommitted: boolean;
  committedBytes: number;
  hungMs: number;
}

export function downloadBandBuggy(
  httpStatus: number,
  bodyBytes: number,
  stallMs: number,
): BandDownloadResult {
  // Zero retries on transient 503 -> permanent tile omission
  if (httpStatus !== 200) {
    return { bandCommitted: false, committedBytes: 0, hungMs: stallMs };
  }
  // Commits temp_path.rename(output_path) even when bodyBytes == 0
  return { bandCommitted: true, committedBytes: bodyBytes, hungMs: stallMs };
}

export function downloadBandFixed(
  attemptsStatuses: number[],
  bodyBytes: number,
  stallMs: number,
  sockReadTimeoutMs = 5000,
): BandDownloadResult {
  const boundedWait = Math.min(stallMs, sockReadTimeoutMs);
  const succeeded = attemptsStatuses.some((s) => s === 200);
  if (!succeeded || bodyBytes <= 0) {
    return { bandCommitted: false, committedBytes: 0, hungMs: boundedWait };
  }
  return { bandCommitted: true, committedBytes: bodyBytes, hungMs: boundedWait };
}
