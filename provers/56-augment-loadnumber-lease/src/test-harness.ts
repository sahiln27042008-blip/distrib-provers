import assert from "node:assert/strict";
import { bookBuggy, bookFixed } from "./model.ts";
const b = { bookedBy: [] as string[] };
bookBuggy(b, "voice"); bookBuggy(b, "email");
assert.equal(b.bookedBy.length, 2);
const f = { bookedBy: [] as string[] };
assert.equal(bookFixed(f, "voice"), true);
assert.equal(bookFixed(f, "email"), false);
console.log("PASS: Augment loadNumber double-booking reproduced and lease exclusion verified.");
