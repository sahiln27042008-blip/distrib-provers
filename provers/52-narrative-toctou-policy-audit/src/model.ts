export function approveBuggy(policyVer: number, reviewVer: number): boolean { return true; }
export function approveFixed(policyVer: number, reviewVer: number): boolean { return policyVer === reviewVer; }
