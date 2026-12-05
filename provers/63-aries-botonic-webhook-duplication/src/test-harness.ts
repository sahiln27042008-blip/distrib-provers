import assert from "node:assert/strict";
import { axiosWaitBuggy, postMessageBuggy, postMessageFixed, type WebhookState } from "./model.ts";

// 1. Post-commit TCP RST + retry duplicates webhook message
const buggyState: WebhookState = { deliveredMessages: [], seenKeys: new Set() };
const first = postMessageBuggy(buggyState, "msg-101", true);
assert.equal(first.ack, 0);
const retry = postMessageBuggy(buggyState, "msg-101", false);
assert.equal(retry.ack, 1);
assert.equal(buggyState.deliveredMessages.length, 2);

// 2. Missing timeout hangs for full 21,167ms stall
assert.equal(axiosWaitBuggy(21167, undefined), 21167);
assert.equal(axiosWaitBuggy(21167, 10000), 10000);

// 3. Fixed Idempotency-Key deduplicates retry
const fixedState: WebhookState = { deliveredMessages: [], seenKeys: new Set() };
assert.equal(postMessageFixed(fixedState, "msg-101", "msg-101", true).ack, 0);
assert.equal(postMessageFixed(fixedState, "msg-101", "msg-101", false).ack, 1);
assert.equal(fixedState.deliveredMessages.length, 1);

console.log("PASS: Aries botonic-core webhook duplication & unbounded Axios stall reproduced and fixed.");
