import assert from "node:assert/strict";
import { rotateBuggy, rotateFixed } from "./model.ts";
const b = { rotations: 0, seenKeys: new Set<string>() };
rotateBuggy(b); rotateBuggy(b);
assert.equal(b.rotations, 2);
const f = { rotations: 0, seenKeys: new Set<string>() };
rotateFixed(f, "verdict-1"); rotateFixed(f, "verdict-1");
assert.equal(f.rotations, 1);
console.log("PASS: Cyrebro IAM double-rotation reproduced and idempotency key verified.");
