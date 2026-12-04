export interface BmsState { handedBack: boolean; epoch: number; }
export function writeBuggy(s: BmsState): boolean { return true; }
export function writeFixed(s: BmsState, batchEpoch: number): boolean { return !s.handedBack && batchEpoch === s.epoch; }
