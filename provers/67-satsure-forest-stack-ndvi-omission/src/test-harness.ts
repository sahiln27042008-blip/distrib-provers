import assert from "node:assert/strict";
import { downloadBandBuggy, downloadBandFixed } from "./model.ts";

// 1. Buggy: transient 503 leaves tile permanently missing
const r503 = downloadBandBuggy(503, 0, 50);
assert.equal(r503.bandCommitted, false);

// 2. Buggy: 0-byte 200 OK is committed as valid .tif, and 21,071ms stall is unbounded
const rEmpty = downloadBandBuggy(200, 0, 21071);
assert.equal(rEmpty.bandCommitted, true);
assert.equal(rEmpty.committedBytes, 0);
assert.equal(rEmpty.hungMs, 21071);

// 3. Fixed: retries transient 503, rejects 0-byte payload, bounds socket read
const rFixed = downloadBandFixed([503, 200], 1152, 21071, 5000);
assert.equal(rFixed.bandCommitted, true);
assert.equal(rFixed.committedBytes, 1152);
assert.equal(rFixed.hungMs, 5000);
assert.equal(downloadBandFixed([200], 0, 50, 5000).bandCommitted, false);

console.log("PASS: SatSure Forest-Stack NDVI 503 omission, 0-byte commit & stall reproduced and fixed.");
