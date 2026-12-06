import assert from "node:assert/strict";
import { runStepBuggy, runStepFixed } from "./model.ts";

const buggy = runStepBuggy([503, 200]);
assert.equal(buggy.ok, false);
assert.equal(buggy.attempts, 1);

const fixed = runStepFixed([503, 200]);
assert.equal(fixed.ok, true);
assert.equal(fixed.attempts, 2);

console.log("PASS: Rival Security sastbench 503 trajectory abort reproduced and transient-5xx retry verified.");
