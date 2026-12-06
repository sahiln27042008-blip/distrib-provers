export function runStepBuggy(statuses: number[]): { ok: boolean; attempts: number } {
  // retrying_call only retries 429/rate-limit strings; transient 503 aborts on attempt 1
  for (let i = 0; i < statuses.length; i++) {
    const s = statuses[i];
    if (s === 200) return { ok: true, attempts: i + 1 };
    if (s === 429) continue;
    return { ok: false, attempts: i + 1 };
  }
  return { ok: false, attempts: statuses.length };
}

export function runStepFixed(statuses: number[]): { ok: boolean; attempts: number } {
  for (let i = 0; i < statuses.length; i++) {
    const s = statuses[i];
    if (s === 200) return { ok: true, attempts: i + 1 };
    if (s === 429 || s >= 500) continue;
    return { ok: false, attempts: i + 1 };
  }
  return { ok: false, attempts: statuses.length };
}
