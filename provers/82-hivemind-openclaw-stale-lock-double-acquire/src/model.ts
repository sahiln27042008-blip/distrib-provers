export function run(fixed: boolean): string[] {
  let lock = 'stale';
  const held: string[] = [];
  const sawA = lock === 'stale';
  const sawB = lock === 'stale';
  for (const [id, saw] of [['A', sawA], ['B', sawB]] as const) {
    if (!saw) continue;
    // buggy: unlink by path. fixed: delete only if still the stale file we read
    if (fixed && lock !== 'stale') continue;
    lock = 'none';
    if (lock === 'none') { lock = id; held.push(id); }
  }
  return held;
}
