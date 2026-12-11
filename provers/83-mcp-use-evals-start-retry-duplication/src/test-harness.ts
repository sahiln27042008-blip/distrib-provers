import assert from "node:assert/strict";
import { simulateStartSuite } from "./model.ts";

const buggy = simulateStartSuite(true, true, false);
assert.equal(buggy.startedRuns, 2, "Unkeyed retry after post-commit RST must duplicate run");

const fixed = simulateStartSuite(true, true, true);
assert.equal(fixed.startedRuns, 1, "Idempotency-Key must bound eval starts to 1");

console.log("PASS: 83-mcp-use-evals-start-retry-duplication harness");
