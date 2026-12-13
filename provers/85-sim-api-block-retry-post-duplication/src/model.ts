export function simulateApiBlockRetry(
  postCommitRst: boolean,
  injectIdempotencyKey: boolean,
): { writes: number } {
  const seen = new Set<string>();
  let writes = 0;
  const key = "exec-1:block-api-1";

  const sendPost = () => {
    if (injectIdempotencyKey) {
      if (seen.has(key)) return;
      seen.add(key);
    }
    writes++;
  };

  sendPost();
  if (postCommitRst) {
    sendPost();
  }
  return { writes };
}
