export function waitForUrlBuggy(budgetMs: number, stallMs: number): { ok: boolean; elapsedMs: number } {
  // requests.get(url) has no timeout= parameter, so a single stalled GET blocks for stallMs
  void budgetMs;
  return { ok: true, elapsedMs: stallMs };
}

export function waitForUrlFixed(budgetMs: number, stallMs: number): { ok: boolean; elapsedMs: number } {
  // requests.get(url, timeout=remaining) bounds each attempt to remaining budget
  if (stallMs > budgetMs) {
    return { ok: false, elapsedMs: budgetMs };
  }
  return { ok: true, elapsedMs: stallMs };
}
