export class UnfencedLessorCluster {
  raftTerm = 1;
  leader1RevokePending = false;
  leaseAlive = true;
  renewedInTerm2 = false;
  staleRevoked = false;

  oldLeaderStartRevoke(): void {
    this.leader1RevokePending = true;
  }
  failoverAndRenew(): void {
    this.raftTerm = 2;
    this.leaseAlive = true;
    this.renewedInTerm2 = true;
  }
  oldLeaderFinishRevoke(): boolean {
    if (!this.leader1RevokePending) return false;
    this.leader1RevokePending = false;
    this.leaseAlive = false;
    if (this.renewedInTerm2) this.staleRevoked = true;
    return true;
  }
}

export class FencedLessorCluster extends UnfencedLessorCluster {
  override oldLeaderFinishRevoke(): boolean {
    if (!this.leader1RevokePending) return false;
    this.leader1RevokePending = false;
    if (this.raftTerm !== 1) return false; // Term/demotec fence rejects stale term-1 revoke
    this.leaseAlive = false;
    return true;
  }
}
