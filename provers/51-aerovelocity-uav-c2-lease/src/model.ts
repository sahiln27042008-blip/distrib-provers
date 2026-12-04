export interface UavState { groundActive: boolean; onboardFailsafe: boolean; epoch: number; }
export function rfDropBuggy(s: UavState): void { s.onboardFailsafe = true; }
export function rfDropFixed(s: UavState): void { s.groundActive = false; s.onboardFailsafe = true; s.epoch += 1; }
