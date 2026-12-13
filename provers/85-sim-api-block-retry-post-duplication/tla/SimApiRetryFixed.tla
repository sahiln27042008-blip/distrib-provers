---- MODULE SimApiRetryFixed ----
EXTENDS Naturals

VARIABLES writes, attempts, keyRecorded, responseLost

vars == <<writes, attempts, keyRecorded, responseLost>>

Init ==
  /\ writes = 0
  /\ attempts = 0
  /\ keyRecorded = FALSE
  /\ responseLost = FALSE

Attempt1CommitAndRst ==
  /\ attempts = 0
  /\ keyRecorded = FALSE
  /\ writes' = writes + 1
  /\ attempts' = 1
  /\ keyRecorded' = TRUE
  /\ responseLost' = TRUE

RetryWithKeyDeduplicated ==
  /\ attempts = 1
  /\ responseLost = TRUE
  /\ keyRecorded = TRUE
  /\ attempts' = 2
  /\ UNCHANGED <<writes, keyRecorded, responseLost>>

Done ==
  /\ attempts = 2
  /\ UNCHANGED vars

Next == Attempt1CommitAndRst \/ RetryWithKeyDeduplicated \/ Done

Spec == Init /\ [][Next]_vars

AtMostOneBlockWrite == writes <= 1
====
