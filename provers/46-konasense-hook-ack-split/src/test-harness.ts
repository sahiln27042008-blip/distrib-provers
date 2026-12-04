import assert from "node:assert/strict";
import { executeBuggy, executeFixed } from "./model.ts";
assert.equal(executeBuggy("DENY", true), true);
assert.equal(executeFixed("DENY", false), false);
console.log("PASS: KonaSense fail-open DENY race reproduced and fail-closed token verified.");
