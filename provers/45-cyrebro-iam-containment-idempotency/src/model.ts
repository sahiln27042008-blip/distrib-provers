export interface IamState { rotations: number; seenKeys: Set<string>; }
export function rotateBuggy(s: IamState): void { s.rotations += 1; }
export function rotateFixed(s: IamState, key: string): void {
  if (s.seenKeys.has(key)) return;
  s.seenKeys.add(key);
  s.rotations += 1;
}
