export interface HazardLog { writes: number; audits: number; }
export function writeBuggy(s: HazardLog, auditDown: boolean): void {
  s.writes += 1;
  if (!auditDown) s.audits += 1;
}
export function writeFixed(s: HazardLog, auditDown: boolean): boolean {
  if (auditDown) return false; // transactional outbox / single DB tx
  s.writes += 1; s.audits += 1; return true;
}
