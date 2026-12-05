export interface WebhookState {
  deliveredMessages: string[];
  seenKeys: Set<string>;
}

export function postMessageBuggy(
  state: WebhookState,
  messageId: string,
  postCommitRst: boolean,
): { ack: number } {
  // Server commits webhook before TCP RST drops the HTTP 200 response
  state.deliveredMessages.push(messageId);
  if (postCommitRst) {
    // handleUnsentInput() sets ack: 0, prompting client retry with no Idempotency-Key
    return { ack: 0 };
  }
  return { ack: 1 };
}

export function postMessageFixed(
  state: WebhookState,
  messageId: string,
  idempotencyKey: string,
  postCommitRst: boolean,
): { ack: number } {
  if (!state.seenKeys.has(idempotencyKey)) {
    state.seenKeys.add(idempotencyKey);
    state.deliveredMessages.push(messageId);
  }
  if (postCommitRst) return { ack: 0 };
  return { ack: 1 };
}

export function axiosWaitBuggy(stallMs: number, timeoutMs?: number): number {
  // Omitting timeout in axios(...) defaults to 0 (infinite wait)
  return timeoutMs && timeoutMs > 0 ? Math.min(stallMs, timeoutMs) : stallMs;
}
