---- MODULE McpUseEvalsRetry ----
EXTENDS Naturals

VARIABLES startedRuns, attempts, responseLost

vars == <<startedRuns, attempts, responseLost>>

Init ==
  /\ startedRuns = 0
  /\ attempts = 0
  /\ responseLost = FALSE

Attempt1CommitAndRst ==
  /\ attempts = 0
  /\ startedRuns' = startedRuns + 1
  /\ attempts' = 1
  /\ responseLost' = TRUE

RetryWithoutKey ==
  /\ attempts = 1
  /\ responseLost = TRUE
  /\ startedRuns' = startedRuns + 1
  /\ attempts' = 2
  /\ UNCHANGED responseLost

Next == Attempt1CommitAndRst \/ RetryWithoutKey

Spec == Init /\ [][Next]_vars

AtMostOneEvalRun == startedRuns <= 1
====
