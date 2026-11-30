export class UnboundedTransferQueue {
  public persistedTasks = [1, 2];
  public dispatched = new Set<number>();
  public exclusiveReaderHighWatermark = 1;

  reloadShardAndAdvance(newWatermark: number): void {
    // Bug: advances watermark past undispatched task 1 & 2
    this.exclusiveReaderHighWatermark = newWatermark;
  }

  scanNextBatch(): number[] {
    return this.persistedTasks.filter((id) => id >= this.exclusiveReaderHighWatermark && !this.dispatched.has(id));
  }
}

export class BoundedTransferQueue {
  public persistedTasks = [1, 2];
  public dispatched = new Set<number>();
  public exclusiveReaderHighWatermark = 1;

  reloadShardAndAdvance(candidateWatermark: number): void {
    const minPending = this.persistedTasks.find((id) => !this.dispatched.has(id));
    this.exclusiveReaderHighWatermark = minPending !== undefined
      ? Math.min(candidateWatermark, minPending)
      : candidateWatermark;
  }

  scanNextBatch(): number[] {
    return this.persistedTasks.filter((id) => id >= this.exclusiveReaderHighWatermark && !this.dispatched.has(id));
  }
}
