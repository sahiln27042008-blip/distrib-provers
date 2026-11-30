export class UnjitteredPeriodicSync {
  public nextTicks: number[];
  public rejections = 0;

  constructor(partitions: number) {
    this.nextTicks = new Array(partitions).fill(60);
  }

  step(burstBudget: number): number {
    const firing = this.nextTicks.filter((t) => t === this.nextTicks[0]).length;
    if (firing > burstBudget) this.rejections += firing - burstBudget;
    this.nextTicks = this.nextTicks.map((t) => t + 60);
    return firing;
  }
}

export class JitteredPeriodicSync {
  public nextTicks: number[];
  public rejections = 0;

  constructor(partitions: number) {
    // Deterministic 10% jitter spread across buckets (simulating backoff.Jitter(interval, 0.1))
    this.nextTicks = Array.from({ length: partitions }, (_, i) => 54 + (i % 13));
  }

  step(burstBudget: number): number {
    const counts = new Map<number, number>();
    for (const t of this.nextTicks) counts.set(t, (counts.get(t) ?? 0) + 1);
    const maxBurst = Math.max(...counts.values());
    if (maxBurst > burstBudget) this.rejections += maxBurst - burstBudget;
    this.nextTicks = this.nextTicks.map((t, i) => t + 54 + (i % 13));
    return maxBurst;
  }
}
