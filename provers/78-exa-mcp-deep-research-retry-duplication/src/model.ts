export function startResearchBuggy(postCommit503Once: boolean): string[] {
  const jobs: string[] = [];
  for (let attempt = 0; attempt <= 2; attempt++) {
    const id = `res-${jobs.length + 1}`;
    jobs.push(id);
    if (attempt === 0 && postCommit503Once) {
      // errorHandler.ts:21,52-58 retries 500/502/503/504 without Idempotency-Key
      continue;
    }
    return jobs;
  }
  return jobs;
}

export function startResearchFixed(postCommit503Once: boolean): string[] {
  const seenKeys = new Set<string>();
  const jobs: string[] = [];
  const key = "mcp-req-1";
  for (let attempt = 0; attempt <= 2; attempt++) {
    if (!seenKeys.has(key)) {
      seenKeys.add(key);
      jobs.push(`res-${jobs.length + 1}`);
    }
    if (attempt === 0 && postCommit503Once) {
      continue;
    }
    return jobs;
  }
  return jobs;
}
