export interface Dexmo { runs: number; keys: Set<string>; }
export function execBuggy(d: Dexmo): void { d.runs += 1; }
export function execFixed(d: Dexmo, key: string): void { if (!d.keys.has(key)) { d.keys.add(key); d.runs += 1; } }
