export interface FetchResult {
  outcome: 'COMPLETED' | 'HUNG' | 'BOUNDED_TIMEOUT';
  hasTimeout: boolean;
}

export function runNoRedirectFetch(stalledMs: number, timeoutMs: number | null): FetchResult {
  if (timeoutMs === null) {
    if (stalledMs > 3000) {
      return { outcome: 'HUNG', hasTimeout: false };
    }
    return { outcome: 'COMPLETED', hasTimeout: false };
  }
  if (stalledMs > timeoutMs) {
    return { outcome: 'BOUNDED_TIMEOUT', hasTimeout: true };
  }
  return { outcome: 'COMPLETED', hasTimeout: true };
}
