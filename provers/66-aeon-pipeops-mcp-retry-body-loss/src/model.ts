export interface DeployState {
  serverDeploys: number;
  sdkRetryErrors: number;
  seenIdemKeys: Set<string>;
}

export function deployBuggy(state: DeployState, postCommitRst: boolean): { ok: boolean; err?: string } {
  // Attempt 1 commits on server
  state.serverDeploys += 1;
  if (postCommitRst) {
    // SDK retries 3 times without GetBody -> "ContentLength=58 with Body length 0"
    state.sdkRetryErrors += 3;
    return { ok: false, err: "request failed after 4 attempts: http: ContentLength=58 with Body length 0" };
  }
  return { ok: true };
}

export function deployFixed(
  state: DeployState,
  idempotencyKey: string,
  postCommitRst: boolean,
): { ok: boolean } {
  // Set req.GetBody + Idempotency-Key so retries preserve body and deduplicate server-side
  if (!state.seenIdemKeys.has(idempotencyKey)) {
    state.seenIdemKeys.add(idempotencyKey);
    state.serverDeploys += 1;
  }
  void postCommitRst;
  return { ok: true };
}
