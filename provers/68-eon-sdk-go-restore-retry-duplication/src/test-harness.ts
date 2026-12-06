import assert from "node:assert/strict";
import { restoreBuggy, restoreFixed, type RestoreState } from "./model.ts";

const buggy: RestoreState = { restoreCalls: 0, unclosedBodies: 0, seenKeys: new Set() };
assert.equal(restoreBuggy(buggy, true), 200);
assert.equal(buggy.restoreCalls, 2);
assert.equal(buggy.unclosedBodies, 1);

const fixed: RestoreState = { restoreCalls: 0, unclosedBodies: 0, seenKeys: new Set() };
assert.equal(restoreFixed(fixed, "restore-snap-1", true), 200);
assert.equal(fixed.restoreCalls, 1);
assert.equal(fixed.unclosedBodies, 0);

console.log("PASS: Eon eon-sdk-go duplicate restore retry reproduced and fixed.");
