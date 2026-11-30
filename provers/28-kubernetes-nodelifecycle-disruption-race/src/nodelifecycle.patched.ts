/**
 * Patched NodeLifecycleController Model
 * Fences in-flight taint commits against disruptionMode / limiterRate.
 */

import { UnpatchedNodeLifecycleController } from "./nodelifecycle.ts";

export class PatchedNodeLifecycleController extends UnpatchedNodeLifecycleController {
  rejectedStaleTaints = 0;

  override handleFullDisruption(): void {
    super.handleFullDisruption();
    this.taintQueued = false;
  }

  override tainterCommit(): boolean {
    if (!this.tainterInFlight) return false;
    this.tainterInFlight = false;
    if (this.disruptionMode !== "normal" || this.limiterRate <= 0) {
      this.rejectedStaleTaints += 1;
      return false;
    }
    this.nodeTainted = true;
    return true;
  }
}
