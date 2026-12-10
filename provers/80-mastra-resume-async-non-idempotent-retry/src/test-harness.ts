import assert from "node:assert/strict";
import { resumeRetryBuggy, resumeRetryFixed } from "./model.ts";

const buggy = resumeRetryBuggy(true);
assert.equal(buggy.retryHttpStatus, 500, "Expected retried resume-async to return 500 WORKFLOW_RUN_NOT_SUSPENDED");
assert.equal(buggy.refunds, 1);

const fixed = resumeRetryFixed(true);
assert.equal(fixed.retryHttpStatus, 200, "Expected idempotent resume-async retry to return cached 200");
assert.equal(fixed.refunds, 1);

console.log("80-mastra-resume-async-non-idempotent-retry harness PASS (buggy status=500, fixed status=200)");
