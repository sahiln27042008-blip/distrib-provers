import assert from "node:assert/strict";
import { submitMediaBuggy, submitMediaFixed, type MediaServerState } from "./media-submit.ts";

const buggyServer: MediaServerState = { creditsCharged: 0, tasksCreated: 0, seenKeys: new Set() };
assert.equal(submitMediaBuggy(buggyServer, true), null);
assert.equal(submitMediaBuggy(buggyServer, false), "task-2");
assert.equal(buggyServer.creditsCharged, 2, "Buggy: retry double-charges credits");

const fixedServer: MediaServerState = { creditsCharged: 0, tasksCreated: 0, seenKeys: new Set() };
const key = "req-upload-123";
assert.equal(submitMediaFixed(fixedServer, key, true), null);
assert.equal(submitMediaFixed(fixedServer, key, false), "task-1");
assert.equal(fixedServer.creditsCharged, 1, "Fixed: retry deduplicates on Idempotency-Key");
console.log("PASS: Reproduced media double-charge on dropped ACK and proved Idempotency-Key fix.");
