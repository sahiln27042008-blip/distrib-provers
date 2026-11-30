/**
 * Unpatched K8s NodeLifecycleController Model
 * Mirrors pkg/controller/nodelifecycle/node_lifecycle_controller.go:
 * - monitorNodeHealth (L772) enqueues unhealthy nodes before handleDisruption (L798)
 * - doNoExecuteTaintingPass (L601-667) pops and calls SwapNodeControllerTaint (L659)
 * - handleDisruption (L1098-1114) sets SwapLimiter(0) and clears taints, but cannot fence in-flight tainter pops
 */

export class UnpatchedNodeLifecycleController {
  disruptionMode: "normal" | "full_disruption" = "normal";
  limiterRate = 1;
  taintQueued = false;
  tainterInFlight = false;
  nodeTainted = false;

  enqueueTaint(): void {
    this.taintQueued = true;
  }

  tainterPop(): boolean {
    if (!this.taintQueued || this.limiterRate <= 0) return false;
    this.taintQueued = false;
    this.tainterInFlight = true;
    return true;
  }

  handleFullDisruption(): void {
    this.disruptionMode = "full_disruption";
    this.nodeTainted = false;
    this.limiterRate = 0;
  }

  tainterCommit(): boolean {
    if (!this.tainterInFlight) return false;
    this.tainterInFlight = false;
    this.nodeTainted = true;
    return true;
  }
}
