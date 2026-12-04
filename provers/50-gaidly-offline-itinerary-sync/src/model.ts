export function syncBuggy(serverStops: string[], offlineStops: string[]): string[] {
  return offlineStops; // blind LWW overwrite drops concurrent group edits
}
export function syncFixed(serverStops: string[], offlineAdds: string[]): string[] {
  return Array.from(new Set([...serverStops, ...offlineAdds])); // CRDT/set merge
}
