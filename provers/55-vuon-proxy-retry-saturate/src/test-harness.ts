import assert from "node:assert/strict";
import { runBuggy, runFixed } from "./model.ts";
assert.equal(runBuggy(5), 5);
assert.equal(runFixed(5, 3), 3);
console.log("PASS: Vuon unbounded retry saturation reproduced and circuit-breaker budget verified.");
