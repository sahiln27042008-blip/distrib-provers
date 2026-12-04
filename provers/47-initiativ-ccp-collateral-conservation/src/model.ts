export interface ClearingState { balance: number; settled: Set<string>; }
export function settleBuggy(s: ClearingState, amt: number): void { s.balance -= amt; }
export function settleFixed(s: ClearingState, txId: string, amt: number): boolean {
  if (s.settled.has(txId) || s.balance < amt) return false;
  s.settled.add(txId); s.balance -= amt; return true;
}
