import assert from "node:assert/strict";
import { waitForUrlBuggy, waitForUrlFixed } from "./model.ts";

const buggy = waitForUrlBuggy(2000, 21000);
assert.equal(buggy.elapsedMs, 21000);

const fixed = waitForUrlFixed(2000, 21000);
assert.equal(fixed.ok, false);
assert.equal(fixed.elapsedMs, 2000);

console.log("PASS: Hiverge hive-cli wait_for_url unbounded hang reproduced and bounded.");
