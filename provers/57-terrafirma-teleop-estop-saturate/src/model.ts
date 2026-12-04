export function sendEstopBuggy(queueLen: number, cap: number): boolean { return queueLen < cap; }
export function sendEstopFixed(_queueLen: number): boolean { return true; } // dedicated priority lane
