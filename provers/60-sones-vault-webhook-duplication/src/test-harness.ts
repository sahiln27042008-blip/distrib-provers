import assert from "node:assert/strict";
import { chargeBuggy, chargeFixed } from "./model.ts";
const b = { charges: 0, msgIds: new Set<string>() };
chargeBuggy(b); chargeBuggy(b); assert.equal(b.charges, 2);
const f = { charges: 0, msgIds: new Set<string>() };
chargeFixed(f, "msg-yes-1"); chargeFixed(f, "msg-yes-1"); assert.equal(f.charges, 1);
console.log("PASS: Sones duplicate Vault charge reproduced and message-id dedup verified.");
