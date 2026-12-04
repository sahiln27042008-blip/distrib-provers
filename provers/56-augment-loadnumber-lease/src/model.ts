export interface Load { bookedBy: string[]; }
export function bookBuggy(l: Load, actor: string): void { l.bookedBy.push(actor); }
export function bookFixed(l: Load, actor: string): boolean {
  if (l.bookedBy.length > 0) return false;
  l.bookedBy.push(actor); return true;
}
