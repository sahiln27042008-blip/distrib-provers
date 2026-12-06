import assert from "node:assert/strict";
import { readStatusBuggy, readStatusFixed } from "./model.ts";

const buggy = readStatusBuggy("", 21000);
assert.equal(buggy.ok, false);
assert.match(buggy.error ?? "", /ValueError/);
assert.equal(buggy.hungMs, 21000);

const fixedTimeout = readStatusFixed("RESP_OK 1.500\r\n", 21000, 2000);
assert.equal(fixedTimeout.ok, false);
assert.equal(fixedTimeout.hungMs, 2000);

const fixedOk = readStatusFixed("RESP_OK 1.500\r\n", 5, 2000);
assert.equal(fixedOk.ok, true);

console.log("PASS: Acutronic acutrol socket hang & ValueError crash reproduced and bounded.");
