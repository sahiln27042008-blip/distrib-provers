export function executeBuggy(policy: "ALLOW" | "DENY", ackTimedOut: boolean): boolean {
  if (ackTimedOut) return true; // fail-open when hook ACK drops
  return policy === "ALLOW";
}
export function executeFixed(policy: "ALLOW" | "DENY", signedAllowToken: boolean): boolean {
  return policy === "ALLOW" && signedAllowToken; // fail-closed
}
