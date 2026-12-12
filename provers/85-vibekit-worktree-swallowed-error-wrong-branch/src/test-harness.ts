import assert from "node:assert/strict";
import { call, type State } from "./model.ts";

const start: State = { worktree: false, unpushed: 1 };

const b1 = call(start, false);
const b2 = call(b1.state, false);
assert.equal(b2.ranOn, "main", "buggy: second call runs on the wrong branch");
assert.equal(b1.state.unpushed, 0, "buggy: unpushed commit dropped from branch");

const f1 = call(start, true);
const f2 = call(f1.state, true);
assert.equal(f2.ranOn, "feat");
assert.equal(f2.state.unpushed, 1);

console.log("PASS: buggy model violates both invariants, fixed model holds them");
