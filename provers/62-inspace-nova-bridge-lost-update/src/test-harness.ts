import assert from "node:assert/strict";
import {
  createPageBuggy,
  createPageFixed,
  patchPageBuggy,
  patchPageFixed,
  type WpStore,
} from "./model.ts";

// 1. Concurrent PATCH lost update reproduction
const sBuggy: WpStore = {
  pages: [{ id: 1, modifiedGmt: 1, sections: ["Initial hero"] }],
  idempotencyIndex: new Map(),
};
const snapshotA = [...sBuggy.pages[0].sections, "Section A (SEO FAQ)"];
const snapshotB = [...sBuggy.pages[0].sections, "Section B (Pricing CTA)"];
assert.equal(patchPageBuggy(sBuggy, 1, snapshotB), 200);
assert.equal(patchPageBuggy(sBuggy, 1, snapshotA), 200);
assert.equal(sBuggy.pages[0].sections.length, 2); // Section B silently overwritten

// 2. Post-commit TCP RST + retry duplicate page creation
createPageBuggy(sBuggy, "SEO Campaign Page");
createPageBuggy(sBuggy, "SEO Campaign Page");
assert.equal(sBuggy.pages.length, 3); // 2 duplicate campaign pages created

// 3. Fixed optimistic concurrency + idempotency key
const sFixed: WpStore = {
  pages: [{ id: 1, modifiedGmt: 1, sections: ["Initial hero"] }],
  idempotencyIndex: new Map(),
};
assert.equal(patchPageFixed(sFixed, 1, 1, ["Initial hero", "Section B (Pricing CTA)"]), 200);
assert.equal(patchPageFixed(sFixed, 1, 1, ["Initial hero", "Section A (SEO FAQ)"]), 409);
const id1 = createPageFixed(sFixed, "SEO Campaign Page", "idem-campaign-1");
const id2 = createPageFixed(sFixed, "SEO Campaign Page", "idem-campaign-1");
assert.equal(id1, id2);
assert.equal(sFixed.pages.length, 2);

console.log("PASS: InSpace NOVA-Bridge-Suite lost-update & duplicate-page bugs reproduced and fixed invariants verified.");
