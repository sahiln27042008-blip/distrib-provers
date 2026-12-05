export interface WpPage {
  id: number;
  modifiedGmt: number;
  sections: string[];
}

export interface WpStore {
  pages: WpPage[];
  idempotencyIndex: Map<string, number>;
}

export function patchPageBuggy(store: WpStore, id: number, expectedSections: string[]): number {
  const page = store.pages.find((p) => p.id === id);
  if (!page) return 404;
  // update_item() overwrites post_content without checking modified_gmt or If-Match
  page.sections = expectedSections;
  page.modifiedGmt += 1;
  return 200;
}

export function patchPageFixed(
  store: WpStore,
  id: number,
  ifMatchModifiedGmt: number,
  newSections: string[],
): number {
  const page = store.pages.find((p) => p.id === id);
  if (!page) return 404;
  if (page.modifiedGmt !== ifMatchModifiedGmt) return 409;
  page.sections = newSections;
  page.modifiedGmt += 1;
  return 200;
}

export function createPageBuggy(store: WpStore, title: string): number {
  const id = store.pages.length + 1;
  store.pages.push({ id, modifiedGmt: 1, sections: [title] });
  return id;
}

export function createPageFixed(store: WpStore, title: string, idempotencyKey: string): number {
  const existing = store.idempotencyIndex.get(idempotencyKey);
  if (existing !== undefined) return existing;
  const id = store.pages.length + 1;
  store.pages.push({ id, modifiedGmt: 1, sections: [title] });
  store.idempotencyIndex.set(idempotencyKey, id);
  return id;
}
