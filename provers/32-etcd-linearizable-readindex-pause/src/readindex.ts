export class UnsyncedReadIndexNode {
  commitIndex = 1;
  appliedIndex = 1;
  minCommitAtStart = 0;
  servedRev = 0;

  writeCommit(): void { this.commitIndex = 2; }
  startRead(): void { this.minCommitAtStart = this.commitIndex; }
  serveRead(): number {
    this.servedRev = this.appliedIndex;
    return this.servedRev;
  }
}

export class LinearizableReadIndexNode extends UnsyncedReadIndexNode {
  readIndex = 0;

  override startRead(): void {
    super.startRead();
    this.readIndex = this.commitIndex;
  }
  applyPending(): void { this.appliedIndex = this.commitIndex; }
  override serveRead(): number {
    if (this.appliedIndex < this.readIndex) return 0; // Wait until appliedIndex >= readIndex
    this.servedRev = this.appliedIndex;
    return this.servedRev;
  }
}
