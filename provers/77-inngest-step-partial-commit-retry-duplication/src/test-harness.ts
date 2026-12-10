import assert from "node:assert/strict";
import { simulateCompoundStepBuggy, simulateSplitStepsFixed } from "./model.ts";

const buggy = simulateCompoundStepBuggy(true);
assert.equal(buggy.charges, 2, "Expected compound step retry to double-charge");
assert.equal(buggy.logs, 1);

const fixed = simulateSplitStepsFixed(true);
assert.equal(fixed.charges, 1, "Expected split memoized steps to charge exactly once");
assert.equal(fixed.logs, 1);

console.log("77-inngest-step-partial-commit-retry-duplication harness PASS (buggy charges=2, fixed charges=1)");
