import assert from "node:assert/strict";
import { sendEstopBuggy, sendEstopFixed } from "./model.ts";
assert.equal(sendEstopBuggy(100, 100), false);
assert.equal(sendEstopFixed(100), true);
console.log("PASS: TerraFirma e-stop starvation reproduced and priority-lane isolation verified.");
