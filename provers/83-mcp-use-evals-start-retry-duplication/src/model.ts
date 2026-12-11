export function simulateStartSuite(
  postCommitRst: boolean,
  runsPollLags: boolean,
  useIdempotencyKey: boolean,
): { startedRuns: number } {
  const seenKeys = new Set<string>();
  let startedRuns = 0;
  const key = "eval-suite-1-attempt-group";

  const sendStart = () => {
    if (useIdempotencyKey) {
      if (seenKeys.has(key)) return;
      seenKeys.add(key);
    }
    startedRuns++;
  };

  sendStart();
  if (postCommitRst && runsPollLags) {
    sendStart();
  }
  return { startedRuns };
}
