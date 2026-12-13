import assert from "node:assert/strict";
import { simulateBulkUpload } from "./model.ts";

const buggy = simulateBulkUpload(true, null);
assert.equal(buggy.status, "hung", "Unbounded reqwest client must hang on stalled socket");

const fixed = simulateBulkUpload(true, 60000);
assert.equal(fixed.status, "bounded_error", "Bounded timeout must fail fast");
assert.ok(Number.isFinite(fixed.elapsedMs) && fixed.elapsedMs <= 60000);

console.log("PASS: 84-siglake-bulk-upload-unbounded-client-hang harness");
