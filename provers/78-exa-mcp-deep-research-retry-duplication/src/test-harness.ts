import assert from "node:assert/strict";
import { startResearchBuggy, startResearchFixed } from "./model.ts";

const buggy = startResearchBuggy(true);
assert.equal(buggy.length, 2, "Expected retryWithBackoff on post-commit 503 to create 2 jobs");

const fixed = startResearchFixed(true);
assert.equal(fixed.length, 1, "Expected Idempotency-Key to deduplicate retry");
console.log("78-exa-mcp-deep-research-retry-duplication harness PASS (buggy jobs=2, fixed jobs=1)");
