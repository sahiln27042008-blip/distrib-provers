/**
 * Patched LeaderElector + Monotonic Fencing Token Storage Boundary
 * Downstream store enforces clientToken >= storeToken (rejects stale epochs).
 */

import { UnfencedLeaderElectionCluster } from "./leader-election.ts";

export class FencedLeaderElectionCluster extends UnfencedLeaderElectionCluster {
  storeToken = 0;
  rejectedStaleWrites = 0;

  override writeDownstream(c: "c1" | "c2", value: string): boolean {
    if (!this.isLeading[c]) return false;
    const token = this.observedRv[c]!;
    if (token < this.storeToken) {
      this.rejectedStaleWrites += 1;
      return false;
    }
    this.storeToken = token;
    this.downstreamWrites.push({ actor: c, epoch: token, value });
    return true;
  }
}
