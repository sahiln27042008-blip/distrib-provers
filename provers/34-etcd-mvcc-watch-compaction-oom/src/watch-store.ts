export class UnboundedVictimWatchStore {
  compactMainRev = 3;
  watcherMinRev = 1;
  chFull = true;
  victimBacklog = 0;

  syncWatchersStep(): void {
    if (this.watcherMinRev < this.compactMainRev && this.chFull) {
      this.victimBacklog += 1;
    }
  }
}

export class BoundedCompactionWatchStore extends UnboundedVictimWatchStore {
  compactedSent = false;

  override syncWatchersStep(): void {
    if (this.watcherMinRev < this.compactMainRev && !this.compactedSent) {
      this.compactedSent = true;
      this.watcherMinRev = this.compactMainRev; // Emit ErrCompacted and close slow watcher
    }
  }
}
