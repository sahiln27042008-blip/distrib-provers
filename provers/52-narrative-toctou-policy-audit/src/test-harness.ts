import assert from "node:assert/strict";
import { approveBuggy, approveFixed } from "./model.ts";
assert.equal(approveBuggy(2, 1), true);
assert.equal(approveFixed(2, 1), false);
console.log("PASS: Narrative TOCTOU stale approval reproduced and CAS version check verified.");
