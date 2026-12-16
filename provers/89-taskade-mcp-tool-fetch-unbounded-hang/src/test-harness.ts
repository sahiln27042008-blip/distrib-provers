import assert from "node:assert/strict";
import { simulateMcpToolCall } from "./model.ts";

assert.equal(simulateMcpToolCall(true, null).status, "hung");
assert.equal(simulateMcpToolCall(true, 15000).status, "bounded_error");
console.log("PASS: 89-taskade-mcp-tool-fetch-unbounded-hang harness");
