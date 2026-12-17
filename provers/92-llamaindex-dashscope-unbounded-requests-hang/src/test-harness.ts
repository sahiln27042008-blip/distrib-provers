import assert from "node:assert/strict";
import { simulateReaderHttp } from "./model.ts";

assert.equal(simulateReaderHttp(true, null).status, "hung");
assert.equal(simulateReaderHttp(true, 30).status, "bounded_error");
console.log("PASS: 92-llamaindex-dashscope-unbounded-requests-hang harness");
