export interface DataPlaneState {
  status: 'IDLE' | 'BLOCKED_FOREVER' | 'COMMITTED' | 'TIMED_OUT';
}

export function stepDataPlaneIngest(
  stalled: boolean,
  fixed: boolean
): DataPlaneState {
  if (!stalled) return { status: 'COMMITTED' };
  return { status: fixed ? 'TIMED_OUT' : 'BLOCKED_FOREVER' };
}
