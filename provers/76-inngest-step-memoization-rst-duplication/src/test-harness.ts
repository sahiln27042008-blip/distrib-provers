import assert from "node:assert/strict";
import { simulateStepMemoBuggy, simulateStepMemoFixed } from "./model.ts";

assert.equal(simulateStepMemoBuggy(true), 2, "Expected TCP RST on 206 response to cause 2 charges");
assert.equal(simulateStepMemoFixed(true), 1, "Expected step-scoped Idempotency-Key to deduplicate retry");
console.log("76-inngest-step-memoization-rst-duplication harness PASS (buggy charges=2, fixed charges=1)");
