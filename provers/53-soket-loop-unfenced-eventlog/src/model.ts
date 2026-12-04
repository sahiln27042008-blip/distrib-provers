export interface EventLog { epoch: number; entries: string[]; }
export function appendBuggy(log: EventLog, entry: string): void { log.entries.push(entry); }
export function appendFenced(log: EventLog, writerEpoch: number, entry: string): boolean {
  if (writerEpoch !== log.epoch) return false; // StoreError::Fenced
  log.entries.push(entry); return true;
}
