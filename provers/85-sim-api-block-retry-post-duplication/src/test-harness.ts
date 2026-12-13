import assert from "node:assert/strict";
import { simulateApiBlockRetry } from "./model.ts";

const buggy = simulateApiBlockRetry(true, false);
assert.equal(buggy.writes, 2, "Unkeyed API block retry after post-commit RST must duplicate write");

const fixed = simulateApiBlockRetry(true, true);
assert.equal(fixed.writes, 1, "Idempotency-Key must bound API block writes to 1");

console.log("PASS: 85-sim-api-block-retry-post-duplication harness");
