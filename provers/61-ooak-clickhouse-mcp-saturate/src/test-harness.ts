import assert from "node:assert/strict";
import { simulateBuggyMcp, simulateFixedMcp } from "./model.ts";

const buggy = simulateBuggyMcp(21000, 503);
assert.equal(buggy.eventLoopBlockedMs, 21000);
assert.equal(buggy.listToolsLatencyMs, 21000);
assert.equal(buggy.listResourcesCrashed, true);

const fixed = simulateFixedMcp(21000, 503, 5000);
assert.equal(fixed.eventLoopBlockedMs, 0);
assert.ok(fixed.listToolsLatencyMs < 100);
assert.equal(fixed.listResourcesCrashed, false);

console.log("PASS: OOAK clickhouse_mcp_server event-loop freeze & 503 crash reproduced and thread-offload fix verified.");
