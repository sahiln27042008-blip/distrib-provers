export function simulateHookDispatch(postCommitRst: boolean, useIdempotencyKey: boolean) {
  const seen = new Set<string>();
  let deliveries = 0;
  const key = "hook-dispatch-1";
  const send = () => {
    if (useIdempotencyKey) {
      if (seen.has(key)) return;
      seen.add(key);
    }
    deliveries++;
  };
  send();
  if (postCommitRst) send();
  return { deliveries };
}
