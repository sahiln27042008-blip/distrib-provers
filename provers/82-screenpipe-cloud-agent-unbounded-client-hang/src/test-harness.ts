import assert from "node:assert/strict";
import { simulateContextFetch } from "./model.ts";

const buggy = simulateContextFetch(true, null);
assert.equal(buggy.status, "hung", "Unbounded reqwest::Client::new() must hang on stalled socket");

const fixed = simulateContextFetch(true, 15000);
assert.equal(fixed.status, "fallback_ok", "Bounded client timeout must fall back to /search");
assert.ok(Number.isFinite(fixed.elapsedMs) && fixed.elapsedMs <= 20000);

console.log("PASS: 82-screenpipe-cloud-agent-unbounded-client-hang harness");
