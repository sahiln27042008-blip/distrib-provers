export interface ErpLedger { postings: number; keys: Set<string>; }
export function postBuggy(l: ErpLedger): void { l.postings += 1; }
export function postFixed(l: ErpLedger, key: string): void {
  if (l.keys.has(key)) return;
  l.keys.add(key); l.postings += 1;
}
