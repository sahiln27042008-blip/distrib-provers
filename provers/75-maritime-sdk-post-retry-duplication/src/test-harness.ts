import assert from "node:assert/strict";
import { simulateMaritimePostBuggy, simulateMaritimePostFixed } from "./model.ts";

const buggyCount = simulateMaritimePostBuggy(2, true);
assert.equal(buggyCount, 2, "Expected unconditional POST retry after RST to create 2 agents");

const fixedNoKey = simulateMaritimePostFixed(2, true, false);
assert.equal(fixedNoKey, 1, "Expected fixed retry_safe gate to avoid retrying non-idempotent POST");

const fixedWithKey = simulateMaritimePostFixed(2, true, true);
assert.equal(fixedWithKey, 1, "Expected Idempotency-Key to deduplicate retry on server");

console.log("75-maritime-sdk-post-retry-duplication harness PASS (buggy created=2, fixed created=1)");
