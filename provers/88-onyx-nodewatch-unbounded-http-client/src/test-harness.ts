import assert from "node:assert/strict";
import { simulateNodewatch } from "./model.ts";

assert.equal(simulateNodewatch(true, null).status, "hung");
assert.equal(simulateNodewatch(true, 15000).status, "bounded_error");
console.log("PASS: 88-onyx-nodewatch-unbounded-http-client harness");
