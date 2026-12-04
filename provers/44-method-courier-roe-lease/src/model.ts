export interface MethodState { roeAllowed: boolean; noStrikeUpdated: boolean; jackalRunning: boolean; roeEpoch: number; }
export function runBuggy(s: MethodState): void {
  if (s.roeAllowed) s.jackalRunning = true; // cached RoE check before Courier disconnect
  s.noStrikeUpdated = true; // No Strike List updated while Jackal still holds stale lease
}
export function runFixed(s: MethodState, dispatchEpoch: number): boolean {
  s.noStrikeUpdated = true;
  s.roeEpoch += 1;
  s.jackalRunning = false; // lease revoked on epoch bump
  return dispatchEpoch === s.roeEpoch && !s.noStrikeUpdated;
}
