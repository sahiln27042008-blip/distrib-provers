export function runBuggy(attempts: number): number { return attempts; }
export function runFixed(attempts: number, maxBudget = 3): number { return Math.min(attempts, maxBudget); }
