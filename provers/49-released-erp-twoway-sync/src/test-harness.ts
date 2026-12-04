import assert from "node:assert/strict";
import { postBuggy, postFixed } from "./model.ts";
const b = { postings: 0, keys: new Set<string>() };
postBuggy(b); postBuggy(b);
assert.equal(b.postings, 2);
const f = { postings: 0, keys: new Set<string>() };
postFixed(f, "pay-1"); postFixed(f, "pay-1");
assert.equal(f.postings, 1);
console.log("PASS: Re-Leased ERP double-posting reproduced and idempotency verified.");
