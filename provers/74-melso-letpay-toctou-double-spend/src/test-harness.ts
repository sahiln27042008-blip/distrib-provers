import assert from "node:assert/strict";
import { concurrentPayBuggy, concurrentPayFixed } from "./model.ts";

const buggyWallet = { balanceCents: 10000, txCount: 0, seenKeys: new Set<string>() };
const buggyApproved = concurrentPayBuggy(buggyWallet, 7000);
assert.equal(buggyApproved, 2);
assert.equal(buggyWallet.balanceCents, -4000, "Expected TOCTOU double-spend to overdraw wallet to -4000");

const fixedWallet = { balanceCents: 10000, txCount: 0, seenKeys: new Set<string>() };
const fixedApproved = concurrentPayFixed(fixedWallet, 7000, "pay-req-1");
assert.equal(fixedApproved, 1);
assert.equal(fixedWallet.balanceCents, 3000);
assert.equal(fixedWallet.txCount, 1);

console.log("74-melso-letpay-toctou-double-spend harness PASS (buggy balance=-4000, fixed balance=3000)");
