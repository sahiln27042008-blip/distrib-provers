import assert from "node:assert/strict";
import { simulateRpcCall } from "./model.ts";

// Buggy default: client.go:78 uses &http.Client{} (Timeout = 0)
const buggy = simulateRpcCall({ timeoutMs: 0 }, true);
assert.equal(buggy.hungForever, true, "Expected Timeout=0 to hang indefinitely on Wiretrap drop");
assert.equal(buggy.completed, false);

// Fixed default: explicit bounded timeout (e.g. 30_000ms)
const fixed = simulateRpcCall({ timeoutMs: 30_000 }, true);
assert.equal(fixed.hungForever, false, "Expected bounded timeout to terminate RPC on drop");
assert.equal(fixed.completed, true);
assert.equal(fixed.elapsedMs, 30_000);

console.log("73-formal-go-sdk-unbounded-hang harness PASS (buggy hung=true, fixed elapsed=30000ms)");
