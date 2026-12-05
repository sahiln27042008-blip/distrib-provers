import assert from "node:assert/strict";
import { runMaintainerBuggy, runMaintainerFixed } from "./model.ts";

const buggy = runMaintainerBuggy(true, 84058, 2);
assert.equal(buggy.maintainerAlive, false);
assert.equal(buggy.activeWorkersOnHost, 2);
assert.equal(buggy.rpcHungMs, 84058);

const fixed = runMaintainerFixed(true, 84058, 2, 5000);
assert.equal(fixed.maintainerAlive, true);
assert.equal(fixed.activeWorkersOnHost, 1);
assert.equal(fixed.rpcHungMs, 5000);

console.log("PASS: Marlowe cbrust maintainer panic, stall & unfenced recovery reproduced and fixed.");
