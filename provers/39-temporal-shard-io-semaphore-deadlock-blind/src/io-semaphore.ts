export class SingleTokenProbeSemaphore {
  public freeTokens: number;
  public wedgedWorkers = 0;
  private readonly capacity: number;

  constructor(capacity: number) {
    this.capacity = capacity;
    this.freeTokens = capacity;
  }

  acquireAndBlackhole(): void {
    if (this.freeTokens > 0) {
      this.freeTokens -= 1;
      this.wedgedWorkers += 1;
    }
  }

  probeDeadlock(): boolean {
    // Bug: Ping() only acquires 1 token, so K > 1 always succeeds even when a worker is wedged
    if (this.freeTokens >= 1) {
      return false; // Detector thinks shard is healthy!
    }
    return true;
  }
}

export class FullCapacityProbeSemaphore {
  public freeTokens: number;
  public wedgedWorkers = 0;
  private readonly capacity: number;

  constructor(capacity: number) {
    this.capacity = capacity;
    this.freeTokens = capacity;
  }

  acquireAndBlackhole(): void {
    if (this.freeTokens > 0) {
      this.freeTokens -= 1;
      this.wedgedWorkers += 1;
    }
  }

  probeDeadlock(): boolean {
    // Fix: Require all K tokens (or per-token hold age check) to detect any wedged holder
    return this.freeTokens < this.capacity;
  }
}
