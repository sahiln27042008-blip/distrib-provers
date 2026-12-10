export function simulateCompoundStepBuggy(auditFailsOnce: boolean): { charges: number; logs: number } {
  let charges = 0;
  let logs = 0;
  for (let attempt = 0; attempt < 2; attempt++) {
    charges++; // POST /charges succeeds (201)
    if (attempt === 0 && auditFailsOnce) {
      // POST /audit/events fails (503) -> step.run throws, Inngest retries whole step
      continue;
    }
    logs++;
    break;
  }
  return { charges, logs };
}

export function simulateSplitStepsFixed(auditFailsOnce: boolean): { charges: number; logs: number } {
  let charges = 0;
  let logs = 0;
  // Step 1: charge (memoized separately)
  charges++;
  // Step 2: audit-log (retried independently without re-running Step 1)
  for (let attempt = 0; attempt < 2; attempt++) {
    if (attempt === 0 && auditFailsOnce) continue;
    logs++;
    break;
  }
  return { charges, logs };
}
