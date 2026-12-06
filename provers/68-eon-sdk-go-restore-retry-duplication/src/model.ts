export interface RestoreState {
  restoreCalls: number;
  unclosedBodies: number;
  seenKeys: Set<string>;
}

export function restoreBuggy(state: RestoreState, postCommit503: boolean): number {
  // Attempt 0 commits restore job
  state.restoreCalls += 1;
  if (postCommit503) {
    // callAPI() retries up to 5 times with 0 backoff, no resp.Body.Close(), and no Idempotency-Key
    state.unclosedBodies += 1;
    state.restoreCalls += 1;
  }
  return 200;
}

export function restoreFixed(
  state: RestoreState,
  idempotencyKey: string,
  postCommit503: boolean,
): number {
  if (!state.seenKeys.has(idempotencyKey)) {
    state.seenKeys.add(idempotencyKey);
    state.restoreCalls += 1;
  }
  void postCommit503;
  return 200;
}
