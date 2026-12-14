import assert from "node:assert/strict";
import { simulateAsyncClientInit } from "./model.ts";

const buggy = simulateAsyncClientInit(true, null);
assert.equal(buggy.status, "hung", "Unbounded requests.get must hang on stalled /v1/ping/");

const fixed = simulateAsyncClientInit(true, 10);
assert.equal(fixed.status, "bounded_error", "Bounded timeout must fail fast");
assert.ok(Number.isFinite(fixed.elapsedMs) && fixed.elapsedMs <= 10000);

console.log("PASS: 86-mem0-async-client-ping-unbounded-hang harness");
