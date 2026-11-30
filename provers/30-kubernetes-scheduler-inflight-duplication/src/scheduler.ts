/**
 * Unpatched vs. Patched Kubernetes Scheduler In-Flight Pod Model
 * Mirrors pkg/scheduler/schedule_one.go (ScheduleOne L68, scheduleOnePod L94, runBindingCycle L142).
 */

export class UnpatchedSchedulerQueue {
  inActiveQ = true;
  inBinding = false;
  bindingCount = 0;

  startBinding(): boolean {
    if (!this.inActiveQ || this.inBinding) return false;
    this.inActiveQ = false;
    this.inBinding = true;
    this.bindingCount += 1;
    return true;
  }

  concurrentRequeue(): boolean {
    if (!this.inBinding || this.inActiveQ) return false;
    this.inActiveQ = true;
    return true;
  }

  duplicateSchedule(): boolean {
    if (!this.inActiveQ) return false;
    this.inActiveQ = false;
    this.bindingCount += 1;
    return true;
  }
}

export class PatchedSchedulerQueue extends UnpatchedSchedulerQueue {
  doneCalled = false;

  override concurrentRequeue(): boolean {
    if (this.inBinding && !this.doneCalled) {
      return false; // Guard: Pod is still in inFlightPods until Done()
    }
    return super.concurrentRequeue();
  }

  finishBinding(): void {
    this.inBinding = false;
    this.doneCalled = true;
  }
}
