export interface SubmitAndWaitResponse {
  error: string;
  hash?: string;
  receipt?: { success?: boolean } | null;
  result?: { success?: boolean } | null;
  success?: boolean;
}

export interface RelayerState {
  queue: Set<number>;
  finalizedOnAmadeus: Set<number>;
  droppedOrders: Set<number>;
}

/**
 * Exact control-flow of bridge/relayer/src/amadeus.js:95-98 (buggy vs fixed).
 */
export function evaluateCallBridge(
  res: SubmitAndWaitResponse,
  fixed: boolean
): { threw: boolean } {
  const ok = res?.receipt?.success ?? res?.result?.success ?? res?.success;
  if (fixed) {
    if (res?.error !== 'ok' || ok !== true) {
      return { threw: true };
    }
    return { threw: false };
  }
  // Upstream buggy check: only throws on explicit `ok === false`.
  if (ok === false) {
    return { threw: true };
  }
  return { threw: false };
}

export function stepDeliverOrder(
  state: RelayerState,
  orderNonce: number,
  nodeResponse: SubmitAndWaitResponse,
  txActuallyFinalized: boolean,
  fixed: boolean
): void {
  if (!state.queue.has(orderNonce)) return;
  if (txActuallyFinalized) {
    state.finalizedOnAmadeus.add(orderNonce);
  }
  const { threw } = evaluateCallBridge(nodeResponse, fixed);
  if (!threw) {
    // worker/index.js:187 deletes q:<chain>:<n> whenever deliverToAmadeus omits it from failed[]
    state.queue.delete(orderNonce);
    if (!state.finalizedOnAmadeus.has(orderNonce)) {
      state.droppedOrders.add(orderNonce);
    }
  }
}
