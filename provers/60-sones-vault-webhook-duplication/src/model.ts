export interface Vault { charges: number; msgIds: Set<string>; }
export function chargeBuggy(v: Vault): void { v.charges += 1; }
export function chargeFixed(v: Vault, msgId: string): void { if (!v.msgIds.has(msgId)) { v.msgIds.add(msgId); v.charges += 1; } }
