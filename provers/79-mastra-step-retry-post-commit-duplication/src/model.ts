export function simulateMastraStepRetryBuggy(rstOnce: boolean): number {
  let refunds = 0;
  for (let attempt = 0; attempt < 3; attempt++) {
    refunds++; // step commits POST /refunds (201)
    if (attempt === 0 && rstOnce) {
      // default.ts:562-586 retries because fetch threw on post-commit TCP RST
      continue;
    }
    break;
  }
  return refunds;
}

export function simulateMastraStepRetryFixed(rstOnce: boolean): number {
  const seenKeys = new Set<string>();
  const key = "run1:execute-mutation";
  let refunds = 0;
  for (let attempt = 0; attempt < 3; attempt++) {
    if (!seenKeys.has(key)) {
      seenKeys.add(key);
      refunds++;
    }
    if (attempt === 0 && rstOnce) {
      continue;
    }
    break;
  }
  return refunds;
}
