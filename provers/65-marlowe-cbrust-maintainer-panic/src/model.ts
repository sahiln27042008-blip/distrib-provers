export interface MaintainerState {
  maintainerAlive: boolean;
  activeWorkersOnHost: number;
  rpcHungMs: number;
}

export function runMaintainerBuggy(mysqlTcpRst: boolean, stallMs: number, replicaCount: number): MaintainerState {
  // .expect("expected connection") / .expect("expected sql success") panics tokio worker on TCP RST
  const maintainerAlive = !mysqlTcpRst;
  // Unfenced InMaintenance scan on startup allows multiple replicas to maintain same host
  const activeWorkersOnHost = replicaCount;
  // Blocking std::sync::Mutex + sync mysql I/O with no gRPC timeout
  const rpcHungMs = stallMs;
  return { maintainerAlive, activeWorkersOnHost, rpcHungMs };
}

export function runMaintainerFixed(
  mysqlTcpRst: boolean,
  stallMs: number,
  replicaCount: number,
  timeoutMs = 5000,
): MaintainerState {
  // Return Result/backoff instead of .expect() panic
  const maintainerAlive = true;
  // Lease/owner fencing ensures at most 1 worker maintains a host
  const activeWorkersOnHost = replicaCount > 0 ? 1 : 0;
  // Bounded query & gRPC timeouts prevent unbounded stalls
  const rpcHungMs = Math.min(stallMs, timeoutMs);
  void mysqlTcpRst;
  return { maintainerAlive, activeWorkersOnHost, rpcHungMs };
}
