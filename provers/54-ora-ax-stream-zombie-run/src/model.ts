export interface JourneyRun { streamDrops: number; status: "running" | "completed"; }
export function finishBuggy(r: JourneyRun): void { if (r.streamDrops <= 5) r.status = "completed"; }
export function finishFixed(r: JourneyRun): void { r.status = "completed"; }
