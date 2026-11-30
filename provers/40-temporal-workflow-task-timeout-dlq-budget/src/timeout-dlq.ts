export class UnboundedBudgetExecutable {
  public unexpectedErrorAttempts = 0;
  public inDLQ = false;
  public timeoutExecuted = false;
  private readonly maxUnexpectedErrorAttempts: number;

  constructor(maxUnexpectedErrorAttempts = 70) {
    this.maxUnexpectedErrorAttempts = maxUnexpectedErrorAttempts;
  }

  handleUnavailableError(): void {
    this.unexpectedErrorAttempts += 1;
    if (this.unexpectedErrorAttempts >= this.maxUnexpectedErrorAttempts) {
      this.inDLQ = true;
    }
  }

  onDBRecoveredExecute(): boolean {
    if (this.inDLQ) return false;
    this.timeoutExecuted = true;
    return true;
  }
}

export class ExpectedRetryExecutable {
  public unexpectedErrorAttempts = 0;
  public inDLQ = false;
  public timeoutExecuted = false;

  handleUnavailableError(): void {
    // Fix: serviceerror.Unavailable is an expected dependency outage error, not counted against DLQ budget
  }

  onDBRecoveredExecute(): boolean {
    if (this.inDLQ) return false;
    this.timeoutExecuted = true;
    return true;
  }
}
