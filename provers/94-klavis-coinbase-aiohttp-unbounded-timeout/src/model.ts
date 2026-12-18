export interface CoinbaseCallResult {
  outcome: 'COMPLETED' | 'HUNG_300S_DEFAULT' | 'BOUNDED_TIMEOUT';
  explicitTimeoutMs: number | null;
}

export function runCoinbaseRequest(stalledMs: number, explicitTimeoutMs: number | null): CoinbaseCallResult {
  const effectiveTimeout = explicitTimeoutMs ?? 300_000;
  if (explicitTimeoutMs === null && stalledMs > 3000) {
    return { outcome: 'HUNG_300S_DEFAULT', explicitTimeoutMs: null };
  }
  if (stalledMs > effectiveTimeout) {
    return { outcome: 'BOUNDED_TIMEOUT', explicitTimeoutMs };
  }
  return { outcome: 'COMPLETED', explicitTimeoutMs };
}
