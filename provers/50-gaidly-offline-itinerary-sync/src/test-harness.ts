import assert from "node:assert/strict";
import { syncBuggy, syncFixed } from "./model.ts";
assert.deepEqual(syncBuggy(["A", "B"], ["A", "C"]), ["A", "C"]); // lost B!
assert.deepEqual(syncFixed(["A", "B"], ["C"]), ["A", "B", "C"]);
console.log("PASS: Gaidly offline lost-update reproduced and CRDT merge verified.");
