import assert from "node:assert/strict";
import { podBTryAcquireBuggy, writeUpstreamFenced, type ElectorState } from "./outpost-elector.ts";

// 1. Reproduce dual-leader split-brain under 16s wall-clock skew
const s: ElectorState = {
  leaseHolder: "A",
  renewWallMs: 100_000,
  podAClockMs: 100_000,
  podBClockMs: 116_000, // +16s wall-clock skew on Pod B's node
  podAActive: true,
  podBActive: false,
  leaseTransitions: 0,
  upstreamEpoch: 0,
};

const acquired = podBTryAcquireBuggy(s);
assert.equal(acquired, true);
assert.equal(s.podAActive && s.podBActive, true, "Buggy: both pods active simultaneously");

// 2. Verify monotonic fencing token (lease_transitions) blocks stale Pod A writes
assert.equal(writeUpstreamFenced(s, "B", s.leaseTransitions), true);
assert.equal(writeUpstreamFenced(s, "A", 0), false, "Fixed: stale epoch 0 fenced out");
console.log("PASS: Reproduced dual-leader split-brain under clock skew and verified epoch fencing.");
