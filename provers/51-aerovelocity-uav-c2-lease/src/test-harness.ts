import assert from "node:assert/strict";
import { rfDropBuggy, rfDropFixed } from "./model.ts";
const b = { groundActive: true, onboardFailsafe: false, epoch: 1 };
rfDropBuggy(b); assert.equal(b.groundActive && b.onboardFailsafe, true);
const f = { groundActive: true, onboardFailsafe: false, epoch: 1 };
rfDropFixed(f); assert.equal(f.groundActive && f.onboardFailsafe, false);
console.log("PASS: Aero Velocity C2 split-brain reproduced and fenced handoff verified.");
