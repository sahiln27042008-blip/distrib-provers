export interface DoorCounters {
  routerCommits: number;
  fallbackCommits: number;
  seenKeys: Set<string>;
}

export function doorForwardBuggy(counters: DoorCounters, postCommitRst: boolean): number {
  // Router commits POST /v1/messages
  counters.routerCommits += 1;
  if (postCommitRst) {
    // Door.ServeHTTP catches transport err, trips, and replays bodyBuf to serveFallback()
    counters.fallbackCommits += 1;
  }
  return 200;
}

export function doorForwardFixed(
  counters: DoorCounters,
  idempotencyKey: string,
  postCommitRst: boolean,
): number {
  counters.seenKeys.add(idempotencyKey);
  counters.routerCommits += 1;
  if (postCommitRst) {
    // Only replay if idempotency key is propagated & enforced, or refuse blind POST replay
    if (!counters.seenKeys.has(idempotencyKey)) {
      counters.fallbackCommits += 1;
    } else {
      return 502;
    }
  }
  return 200;
}
