export interface RestDoerState {
  phase: 'IDLE' | 'WAITING' | 'DONE' | 'TIMED_OUT';
  hasTimeout: boolean;
}

export function stepRestMutation(
  method: 'GET' | 'POST',
  packetDropped: boolean,
  fixed: boolean
): RestDoerState {
  const hasTimeout = method === 'GET' ? true : fixed;
  if (!packetDropped) {
    return { phase: 'DONE', hasTimeout };
  }
  return { phase: hasTimeout ? 'TIMED_OUT' : 'WAITING', hasTimeout };
}
