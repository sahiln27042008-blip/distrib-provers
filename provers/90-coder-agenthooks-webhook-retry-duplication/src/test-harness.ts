import assert from "node:assert/strict";
import { simulateHookDispatch } from "./model.ts";

assert.equal(simulateHookDispatch(true, false).deliveries, 2);
assert.equal(simulateHookDispatch(true, true).deliveries, 1);
console.log("PASS: 90-coder-agenthooks-webhook-retry-duplication harness");
