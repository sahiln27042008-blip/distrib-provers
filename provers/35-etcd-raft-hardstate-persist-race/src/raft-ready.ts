export class UnfencedRaftReadyLoop {
  votedFor: Record<string, string | null> = { n1: null, n2: null, n3: null };
  persistedVote: Record<string, string | null> = { n1: null, n2: null, n3: null };
  votesSent: Record<string, Set<string>> = { n1: new Set(), n2: new Set(), n3: new Set() };
  leaders = new Set<string>();

  voteAndSendBeforePersist(voter: string, cand: string): boolean {
    if (this.votedFor[voter] !== null) return false;
    this.votedFor[voter] = cand;
    this.votesSent[cand]!.add(voter);
    return true;
  }
  crashAndRecover(s: string): void {
    this.votedFor[s] = this.persistedVote[s]!;
  }
  tryBecomeLeader(cand: string): boolean {
    if (this.votesSent[cand]!.size >= 2) {
      this.leaders.add(cand);
      return true;
    }
    return false;
  }
}

export class PersistedRaftReadyLoop extends UnfencedRaftReadyLoop {
  override voteAndSendBeforePersist(voter: string, cand: string): boolean {
    if (this.votedFor[voter] !== null) return false;
    this.votedFor[voter] = cand;
    this.persistedVote[voter] = cand; // Persist HardState before sending vote messages
    this.votesSent[cand]!.add(voter);
    return true;
  }
}
