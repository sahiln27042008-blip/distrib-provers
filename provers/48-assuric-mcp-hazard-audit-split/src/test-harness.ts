import assert from "node:assert/strict";
import { writeBuggy, writeFixed } from "./model.ts";
const b = { writes: 0, audits: 0 };
writeBuggy(b, true);
assert.notEqual(b.writes, b.audits);
const f = { writes: 0, audits: 0 };
assert.equal(writeFixed(f, true), false);
assert.equal(f.writes, f.audits);
console.log("PASS: Assuric hazard-audit split reproduced and atomic commit verified.");
