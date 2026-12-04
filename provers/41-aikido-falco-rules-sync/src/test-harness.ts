import assert from "node:assert/strict";
import { heartbeatBuggy, heartbeatFixed, type ClusterState } from "./falco-sync.ts";

// 1. Reproduce silent Falco rule drift on transient K8s API failure
const buggy: ClusterState = {
  serverRules: ["rule-a", "rule-b"],
  memRules: ["rule-a"],
  configMapRules: ["rule-a"],
  falcoRunningRules: ["rule-a"],
  k8sApiHealthy: false, // transient API blip / 409 conflict
};

heartbeatBuggy(buggy);
buggy.k8sApiHealthy = true; // K8s API recovers
heartbeatBuggy(buggy);     // next heartbeat sees memRules == serverRules -> skips!

assert.deepEqual(buggy.memRules, ["rule-a", "rule-b"]);
assert.deepEqual(buggy.configMapRules, ["rule-a"], "Buggy: ConfigMap remains permanently stale");
assert.deepEqual(buggy.falcoRunningRules, ["rule-a"], "Buggy: Falco remains permanently stale");

// 2. Verify fixed commit order converges after K8s API recovers
const fixed: ClusterState = {
  serverRules: ["rule-a", "rule-b"],
  memRules: ["rule-a"],
  configMapRules: ["rule-a"],
  falcoRunningRules: ["rule-a"],
  k8sApiHealthy: false,
};

heartbeatFixed(fixed);
fixed.k8sApiHealthy = true;
heartbeatFixed(fixed);

assert.deepEqual(fixed.memRules, ["rule-a", "rule-b"]);
assert.deepEqual(fixed.configMapRules, ["rule-a", "rule-b"], "Fixed: ConfigMap converges");
assert.deepEqual(fixed.falcoRunningRules, ["rule-a", "rule-b"], "Fixed: Falco converges");

console.log("PASS: Reproduced silent drift on buggy model and proved convergence on fixed model.");
