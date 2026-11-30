/**
 * Unpatched Kubelet StatusManager Model
 * Mirrors pkg/kubelet/status/status_manager.go (syncPod L1394-1402, needsUpdate L1470-1474):
 * - syncPod() returns early on 404 NotFound without clearing podStatuses or updating apiStatusVersions
 * - needsUpdate() continues returning true on every syncBatch() tick
 */

export class UnpatchedKubeletStatusManager {
  serverPodExists = true;
  hasLocalStatus = true;
  apiStatusVersion = 0;
  localVersion = 1;
  getCalls404 = 0;

  serverDeletePod(): void {
    this.serverPodExists = false;
  }

  needsUpdate(): boolean {
    if (!this.hasLocalStatus) return false;
    return this.apiStatusVersion < this.localVersion;
  }

  syncTick(): "404_ignored" | "updated" | "noop" {
    if (!this.needsUpdate()) return "noop";
    if (!this.serverPodExists) {
      this.getCalls404 += 1;
      // L1395-1401: returns early without deletePodStatus() or apiStatusVersions update
      return "404_ignored";
    }
    this.apiStatusVersion = this.localVersion;
    return "updated";
  }
}
