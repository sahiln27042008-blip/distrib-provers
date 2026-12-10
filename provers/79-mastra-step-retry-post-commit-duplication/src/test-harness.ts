import assert from "node:assert/strict";
import { simulateMastraStepRetryBuggy, simulateMastraStepRetryFixed } from "./model.ts";

assert.equal(simulateMastraStepRetryBuggy(true), 2, "Expected step retry after post-commit RST to issue 2 refunds");
assert.equal(simulateMastraStepRetryFixed(true), 1, "Expected step-scoped Idempotency-Key to deduplicate retry");
console.log("79-mastra-step-retry-post-commit-duplication harness PASS (buggy refunds=2, fixed refunds=1)");
