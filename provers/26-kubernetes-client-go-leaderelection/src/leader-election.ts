/**
 * Unpatched kubernetes/client-go LeaderElector Model
 * Mirrors tools/leaderelection/leaderelection.go (L284-303, L749-821, L874-890):
 * - observedTime stamped via client-side local clock
 * - optimistic resourceVersion protects Lease object only, not downstream writes
 */

export interface WriteRecord {
  actor: string;
  epoch: number;
  value: string;
}

export class UnfencedLeaderElectionCluster {
  holder = "none";
  rv = 0;
  readonly leaseDurationMs: number;
  readonly renewDeadlineMs: number;
  localClock: Record<string, number> = { c1: 1, c2: 1 };
  observedTime: Record<string, number> = { c1: 0, c2: 0 };
  observedHolder: Record<string, string> = { c1: "none", c2: "none" };
  observedRv: Record<string, number> = { c1: 0, c2: 0 };
  isLeading: Record<string, boolean> = { c1: false, c2: false };
  downstreamWrites: WriteRecord[] = [];

  constructor(leaseDurationMs = 15000, renewDeadlineMs = 10000) {
    this.leaseDurationMs = leaseDurationMs;
    this.renewDeadlineMs = renewDeadlineMs;
  }

  clientGet(c: "c1" | "c2"): void {
    this.observedHolder[c] = this.holder;
    this.observedRv[c] = this.rv;
    this.observedTime[c] = this.localClock[c]!;
  }

  tryAcquireOrRenew(c: "c1" | "c2"): boolean {
    const expiredLocally =
      this.localClock[c]! >= this.observedTime[c]! + this.leaseDurationMs;
    if (
      this.observedHolder[c] !== "none" &&
      this.observedHolder[c] !== c &&
      !expiredLocally
    ) {
      return false;
    }
    if (this.rv !== this.observedRv[c]) {
      return false;
    }
    this.holder = c;
    this.rv += 1;
    this.observedHolder[c] = c;
    this.observedRv[c] = this.rv;
    this.observedTime[c] = this.localClock[c]!;
    this.isLeading[c] = true;
    return true;
  }

  advanceClock(c: "c1" | "c2", deltaMs: number): void {
    this.localClock[c]! += deltaMs;
  }

  writeDownstream(c: "c1" | "c2", value: string): boolean {
    if (!this.isLeading[c]) return false;
    this.downstreamWrites.push({ actor: c, epoch: this.observedRv[c]!, value });
    return true;
  }
}
