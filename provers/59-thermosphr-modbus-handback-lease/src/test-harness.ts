import assert from "node:assert/strict";
import { writeBuggy, writeFixed } from "./model.ts";
assert.equal(writeBuggy({ handedBack: true, epoch: 2 }), true);
assert.equal(writeFixed({ handedBack: true, epoch: 2 }, 1), false);
console.log("PASS: Thermosphr hand-back race reproduced and epoch fencing verified.");
