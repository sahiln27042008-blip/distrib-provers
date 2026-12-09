export interface ClientConfig {
  timeoutMs: number;
}

export interface RpcOutcome {
  completed: boolean;
  hungForever: boolean;
  elapsedMs: number;
}

export function simulateRpcCall(cfg: ClientConfig, wireDropped: boolean): RpcOutcome {
  if (!wireDropped) {
    return { completed: true, hungForever: false, elapsedMs: 12 };
  }
  if (cfg.timeoutMs <= 0) {
    return { completed: false, hungForever: true, elapsedMs: Number.POSITIVE_INFINITY };
  }
  return { completed: true, hungForever: false, elapsedMs: cfg.timeoutMs };
}
