import assert from "node:assert/strict";
import { simulateStripePost } from "./model.ts";

assert.equal(simulateStripePost(true, null).status, "hung");
assert.equal(simulateStripePost(true, 15000).status, "bounded_error");
console.log("PASS: 87-agentjam-stripe-fetch-unbounded-hang harness");
