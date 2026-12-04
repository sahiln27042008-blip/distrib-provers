import assert from "node:assert/strict";
import { execBuggy, execFixed } from "./model.ts";
const b = { runs: 0, keys: new Set<string>() };
execBuggy(b); execBuggy(b); assert.equal(b.runs, 2);
const f = { runs: 0, keys: new Set<string>() };
execFixed(f, "traj-1"); execFixed(f, "traj-1"); assert.equal(f.runs, 1);
console.log("PASS: VLAI Dexmo duplicate trajectory reproduced and idempotency verified.");
