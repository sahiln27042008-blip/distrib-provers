---- MODULE SimApiRetry ----
EXTENDS Naturals

VARIABLES writes, attempts, responseLost

vars == <<writes, attempts, responseLost>>

Init ==
  /\ writes = 0
  /\ attempts = 0
  /\ responseLost = FALSE

Attempt1CommitAndRst ==
  /\ attempts = 0
  /\ writes' = writes + 1
  /\ attempts' = 1
  /\ responseLost' = TRUE

RetryWithoutKey ==
  /\ attempts = 1
  /\ responseLost = TRUE
  /\ writes' = writes + 1
  /\ attempts' = 2
  /\ UNCHANGED responseLost

Next == Attempt1CommitAndRst \/ RetryWithoutKey

Spec == Init /\ [][Next]_vars

AtMostOneBlockWrite == writes <= 1
====
