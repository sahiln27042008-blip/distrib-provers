/**
 * Patched Kubelet StatusManager Model
 * Evicts local podStatuses entry immediately when API Server returns 404 NotFound.
 */

import { UnpatchedKubeletStatusManager } from "./status-manager.ts";

export class PatchedKubeletStatusManager extends UnpatchedKubeletStatusManager {
  override syncTick(): "404_ignored" | "updated" | "noop" {
    if (!this.needsUpdate()) return "noop";
    if (!this.serverPodExists) {
      this.getCalls404 += 1;
      this.hasLocalStatus = false;
      return "404_ignored";
    }
    this.apiStatusVersion = this.localVersion;
    return "updated";
  }
}
