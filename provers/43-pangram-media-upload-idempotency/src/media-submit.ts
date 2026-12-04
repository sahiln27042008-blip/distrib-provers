// Deterministic model of pangramlabs/pangram-sdk (commit ea7b566)
// pangram/media.py:107-140 (_media_submit)

export interface MediaServerState {
  creditsCharged: number;
  tasksCreated: number;
  seenKeys: Set<string>;
}

export function submitMediaBuggy(server: MediaServerState, dropResponse: boolean): string | null {
  // _media_submit sends POST without Idempotency-Key
  server.creditsCharged += 1;
  server.tasksCreated += 1;
  if (dropResponse) return null; // caller sees RequestException and has no task_id
  return `task-${server.tasksCreated}`;
}

export function submitMediaFixed(
  server: MediaServerState,
  idempotencyKey: string,
  dropResponse: boolean
): string | null {
  if (!server.seenKeys.has(idempotencyKey)) {
    server.seenKeys.add(idempotencyKey);
    server.creditsCharged += 1;
    server.tasksCreated += 1;
  }
  if (dropResponse) return null;
  return `task-${server.tasksCreated}`;
}
