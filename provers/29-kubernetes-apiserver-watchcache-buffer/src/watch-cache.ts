/**
 * Unpatched API Server WatchCache Cyclic Buffer Model
 * Mirrors staging/src/k8s.io/apiserver/pkg/storage/cacher/watch_cache.go (L247-254, L641-666).
 */

export class UnpatchedWatchCache {
  readonly bufferCap: number;
  headRV = 1;
  oldestRV = 1;
  watcherRV = 1;
  missedEvents = false;
  relistCount = 0;

  constructor(bufferCap = 2) {
    this.bufferCap = bufferCap;
  }

  writeEvent(): void {
    this.headRV += 1;
    if (this.headRV - this.oldestRV >= this.bufferCap) {
      this.oldestRV += 1;
    }
  }

  watcherPoll(): "ok" | "too_old_relist" {
    if (this.watcherRV < this.oldestRV) {
      this.missedEvents = true;
      this.relistCount += 1;
      this.watcherRV = this.headRV;
      return "too_old_relist";
    }
    if (this.watcherRV < this.headRV) {
      this.watcherRV += 1;
    }
    return "ok";
  }
}

export class PatchedWatchCache extends UnpatchedWatchCache {
  override writeEvent(): boolean {
    if (this.headRV + 1 - this.watcherRV >= this.bufferCap) {
      return false; // Backpressure / retain active watcher window
    }
    this.headRV += 1;
    return true;
  }
}
