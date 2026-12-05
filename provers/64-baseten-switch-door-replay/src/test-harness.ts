import assert from "node:assert/strict";
import { doorForwardBuggy, doorForwardFixed, type DoorCounters } from "./model.ts";

// 1. Post-commit TCP RST causes Door to replay POST to fallback -> 2 total commits
const buggy: DoorCounters = { routerCommits: 0, fallbackCommits: 0, seenKeys: new Set() };
assert.equal(doorForwardBuggy(buggy, true), 200);
assert.equal(buggy.routerCommits + buggy.fallbackCommits, 2);

// 2. Fixed: prevents duplicate upstream execution across failover
const fixed: DoorCounters = { routerCommits: 0, fallbackCommits: 0, seenKeys: new Set() };
assert.equal(doorForwardFixed(fixed, "req-1", true), 502);
assert.equal(fixed.routerCommits + fixed.fallbackCommits, 1);

console.log("PASS: Baseten baseten-switch Door duplicate failover replay reproduced and guarded.");
