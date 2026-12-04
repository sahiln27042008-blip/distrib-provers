import assert from "node:assert/strict";
import { runBuggy, runFixed } from "./model.ts";
const b = { roeAllowed: true, noStrikeUpdated: false, jackalRunning: false, roeEpoch: 1 };
runBuggy(b);
assert.equal(b.jackalRunning && b.noStrikeUpdated, true);
const f = { roeAllowed: true, noStrikeUpdated: false, jackalRunning: false, roeEpoch: 1 };
assert.equal(runFixed(f, 1), false);
assert.equal(f.jackalRunning, false);
console.log("PASS: Method Security RoE lease split reproduced and epoch fencing verified.");
