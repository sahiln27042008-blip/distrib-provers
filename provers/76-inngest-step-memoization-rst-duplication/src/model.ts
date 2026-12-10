export function simulateStepMemoBuggy(rstOn206Response: boolean): number {
  let charges = 0;
  let memoized = false;
  for (let attempt = 0; attempt < 2; attempt++) {
    if (!memoized) {
      charges++; // Worker runs step.run("execute-mutation") -> POST /charges commits 201
      if (attempt === 0 && rstOn206Response) {
        // Executor gets resp == nil (httpdriver.go:376), never calls HandleGeneratorResponse -> memoized stays false
        continue;
      }
      memoized = true;
    }
  }
  return charges;
}

export function simulateStepMemoFixed(rstOn206Response: boolean): number {
  const seenKeys = new Set<string>();
  const key = "run1:execute-mutation";
  let charges = 0;
  let memoized = false;
  for (let attempt = 0; attempt < 2; attempt++) {
    if (!memoized) {
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        charges++;
      }
      if (attempt === 0 && rstOn206Response) {
        continue;
      }
      memoized = true;
    }
  }
  return charges;
}
