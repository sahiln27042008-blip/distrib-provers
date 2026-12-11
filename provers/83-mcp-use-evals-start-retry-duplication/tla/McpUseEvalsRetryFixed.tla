---- MODULE McpUseEvalsRetryFixed ----
EXTENDS Naturals

VARIABLES startedRuns, attempts, keyRecorded, responseLost

vars == <<startedRuns, attempts, keyRecorded, responseLost>>

Init ==
  /\ startedRuns = 0
  /\ attempts = 0
  /\ keyRecorded = FALSE
  /\ responseLost = FALSE

Attempt1CommitAndRst ==
  /\ attempts = 0
  /\ keyRecorded = FALSE
  /\ startedRuns' = startedRuns + 1
  /\ attempts' = 1
  /\ keyRecorded' = TRUE
  /\ responseLost' = TRUE

RetryWithKeyDeduplicated ==
  /\ attempts = 1
  /\ responseLost = TRUE
  /\ keyRecorded = TRUE
  /\ attempts' = 2
  /\ UNCHANGED <<startedRuns, keyRecorded, responseLost>>

Done ==
  /\ attempts = 2
  /\ UNCHANGED vars

Next == Attempt1CommitAndRst \/ RetryWithKeyDeduplicated \/ Done

Spec == Init /\ [][Next]_vars

AtMostOneEvalRun == startedRuns <= 1
====
