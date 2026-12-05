import assert from "node:assert/strict";
import { deployBuggy, deployFixed, type DeployState } from "./model.ts";

// 1. Buggy: post-commit RST causes 3 broken SDK retries (drained body) + agent retry -> 2 server deploys
const buggy: DeployState = { serverDeploys: 0, sdkRetryErrors: 0, seenIdemKeys: new Set() };
const r1 = deployBuggy(buggy, true);
assert.equal(r1.ok, false);
assert.equal(buggy.sdkRetryErrors, 3);
const r2 = deployBuggy(buggy, false);
assert.equal(r2.ok, true);
assert.equal(buggy.serverDeploys, 2);

// 2. Fixed: GetBody + Idempotency-Key keeps deploys == 1 across retries
const fixed: DeployState = { serverDeploys: 0, sdkRetryErrors: 0, seenIdemKeys: new Set() };
assert.equal(deployFixed(fixed, "deploy-proj-1-req-1", true).ok, true);
assert.equal(deployFixed(fixed, "deploy-proj-1-req-1", false).ok, true);
assert.equal(fixed.serverDeploys, 1);

console.log("PASS: Aeon/PipeOps MCP drained-body retry & duplicate deploy reproduced and fixed.");
