export class UnfencedEtcdMutex {
  leaseHolder: string | null = null;
  rev = 0;
  clientRev: Record<string, number> = { c1: 0, c2: 0 };
  inCriticalSection: Record<string, boolean> = { c1: false, c2: false };

  acquire(c: "c1" | "c2"): boolean {
    if (this.leaseHolder !== null) return false;
    this.rev += 1;
    this.leaseHolder = c;
    this.clientRev[c] = this.rev;
    this.inCriticalSection[c] = true;
    return true;
  }
  expireSession(c: "c1" | "c2"): void {
    if (this.leaseHolder === c) this.leaseHolder = null;
  }
}

export class FencedEtcdMutex extends UnfencedEtcdMutex {
  storeRev = 0;
  rejectedStaleWrites = 0;

  writeWithIsOwnerTxn(c: "c1" | "c2"): boolean {
    if (!this.inCriticalSection[c]) return false;
    const myRev = this.clientRev[c]!;
    if (myRev < this.storeRev) {
      this.rejectedStaleWrites += 1;
      return false;
    }
    this.storeRev = myRev;
    return true;
  }
}
