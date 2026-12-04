import assert from "node:assert/strict";
import { finishBuggy, finishFixed } from "./model.ts";
const b = { streamDrops: 6, status: "running" as const };
finishBuggy(b); assert.equal(b.status, "running");
const f = { streamDrops: 6, status: "running" as const };
finishFixed(f); assert.equal(f.status, "completed");
console.log("PASS: ora/ax zombie 'running' run reproduced and server-side finalization verified.");
