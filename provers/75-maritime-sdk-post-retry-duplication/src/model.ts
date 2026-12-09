export function simulateMaritimePostBuggy(maxRetries: number, rstOnFirstResp: boolean): number {
  let created = 0;
  for (let attempt = 0; attempt <= maxRetries; attempt++) {
    created++;
    if (attempt === 0 && rstOnFirstResp) {
      // _http.py:107-111 retries URLError/OSError regardless of retry_safe
      continue;
    }
    break;
  }
  return created;
}

export function simulateMaritimePostFixed(maxRetries: number, rstOnFirstResp: boolean, hasIdempotencyKey: boolean): number {
  const seenKeys = new Set<string>();
  let created = 0;
  const key = hasIdempotencyKey ? "idem-1" : null;
  for (let attempt = 0; attempt <= maxRetries; attempt++) {
    if (!hasIdempotencyKey && attempt > 0) {
      // Do not retry non-idempotent POST without an Idempotency-Key
      break;
    }
    if (!key || !seenKeys.has(key)) {
      if (key) seenKeys.add(key);
      created++;
    }
    if (attempt === 0 && rstOnFirstResp) {
      continue;
    }
    break;
  }
  return created;
}
