import assert from "node:assert/strict";
import { postCallBuggy, postCallFixed } from "./model.ts";

// 1. Buggy SDK drops call + recording_upload permanently on single transient 503 and logs config.call_id=None
const buggy = postCallBuggy("tuner-503-1", null, [503, 200]);
assert.equal(buggy.delivered, false);
assert.equal(buggy.recordingUploadIssued, false);
assert.equal(buggy.attempts, 1);
assert.equal(buggy.loggedCallId, null);

// 2. Fixed SDK retries transient 5xx/429 (idempotent via call_id/409) and recovers recording_upload
const fixed = postCallFixed("tuner-503-1", [503, 200]);
assert.equal(fixed.delivered, true);
assert.equal(fixed.recordingUploadIssued, true);
assert.equal(fixed.attempts, 2);
assert.equal(fixed.loggedCallId, "tuner-503-1");

console.log("PASS: Tuner pipecat SDK 503 telemetry/recording drop reproduced and transient-5xx retry verified.");
