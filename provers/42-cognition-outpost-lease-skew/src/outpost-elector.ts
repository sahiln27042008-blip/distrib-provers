// Deterministic model of CognitionAI/devin-outpost-k8s (commit c5909d8)
// src/elector.rs:67-84, 92, 117-141

export interface ElectorState {
  leaseHolder: "A" | "B";
  renewWallMs: number;
  podAClockMs: number;
  podBClockMs: number;
  podAActive: boolean;
  podBActive: boolean;
  leaseTransitions: number;
  upstreamEpoch: number;
}

const LEASE_DURATION_MS = 15_000;

export function podBTryAcquireBuggy(s: ElectorState): boolean {
  const expired = s.podBClockMs - s.renewWallMs >= LEASE_DURATION_MS;
  if (s.leaseHolder !== "B" && !expired) return false;
  s.leaseHolder = "B";
  s.renewWallMs = s.podBClockMs;
  s.leaseTransitions += 1;
  s.podBActive = true; // Pod A is still active until its next 5s renew check!
  return true;
}

export function writeUpstreamFenced(
  s: ElectorState,
  actor: "A" | "B",
  actorEpoch: number
): boolean {
  if (actorEpoch < s.upstreamEpoch) return false; // Fenced out!
  s.upstreamEpoch = actorEpoch;
  if (actor === "B") s.podAActive = false;
  return true;
}
