import assert from "node:assert/strict";
import { simulateCloudExport } from "./model.ts";

assert.equal(simulateCloudExport(true, null).status, "hung");
assert.equal(simulateCloudExport(true, 15000).status, "bounded_error");
console.log("PASS: 91-dagger-telemetry-unbounded-http-client harness");
