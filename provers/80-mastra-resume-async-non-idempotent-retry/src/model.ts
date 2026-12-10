export function resumeRetryBuggy(rstOnFirstResp: boolean): { retryHttpStatus: number; refunds: number } {
  let runStatus: "suspended" | "success" = "suspended";
  let refunds = 0;
  // Attempt 1: succeeds and commits
  runStatus = "success";
  refunds = 1;
  if (!rstOnFirstResp) return { retryHttpStatus: 200, refunds };
  // Attempt 2 (caller retry after TCP RST): workflows.ts:954 throws 500 WORKFLOW_RUN_NOT_SUSPENDED
  return { retryHttpStatus: runStatus === "suspended" ? 200 : 500, refunds };
}

export function resumeRetryFixed(rstOnFirstResp: boolean): { retryHttpStatus: number; refunds: number } {
  let runStatus: "suspended" | "success" = "suspended";
  let refunds = 0;
  runStatus = "success";
  refunds = 1;
  if (!rstOnFirstResp) return { retryHttpStatus: 200, refunds };
  // Fixed: if run already transitioned to "success" (and matches Idempotency-Key / step), return stored 200 snapshot
  return { retryHttpStatus: runStatus === "success" ? 200 : 500, refunds };
}
