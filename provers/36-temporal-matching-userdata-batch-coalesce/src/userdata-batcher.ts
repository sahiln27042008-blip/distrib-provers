export class UnfencedUserDataBatcher {
  public persistedVal = "v0";
  public persistedVer = 0;
  private batchMap = new Map<string, string>();
  public managerCache = new Map<string, { val: string; ver: number }>([
    ["m1", { val: "v0", ver: 0 }],
    ["m2", { val: "v0", ver: 0 }],
  ]);

  enqueue(taskQueue: string, val: string): void {
    this.batchMap.set(taskQueue, val);
  }

  flushAndSharedAck(taskQueue: string, callers: string[]): void {
    const winner = this.batchMap.get(taskQueue);
    if (!winner) return;
    this.persistedVal = winner;
    this.persistedVer += 1;
    this.batchMap.delete(taskQueue);
    for (const c of callers) {
      // Bug: both callers receive nil error and bump local cache to persistedVer
      this.managerCache.set(c, { val: c === "m1" ? "m1-data" : winner, ver: this.persistedVer });
    }
  }

  casWrite(caller: string, newVal: string): boolean {
    const cached = this.managerCache.get(caller)!;
    if (cached.ver !== this.persistedVer) return false;
    this.persistedVal = newVal;
    this.persistedVer += 1;
    return true;
  }
}

export class FencedUserDataBatcher {
  public persistedVal = "v0";
  public persistedVer = 0;
  private batchMap = new Map<string, { caller: string; val: string }>();

  enqueue(taskQueue: string, caller: string, val: string): boolean {
    if (this.batchMap.has(taskQueue)) {
      return false; // Reject or chain instead of silently overwriting
    }
    this.batchMap.set(taskQueue, { caller, val });
    return true;
  }

  flush(taskQueue: string): string | null {
    const entry = this.batchMap.get(taskQueue);
    if (!entry) return null;
    this.persistedVal = entry.val;
    this.persistedVer += 1;
    this.batchMap.delete(taskQueue);
    return entry.caller;
  }
}
