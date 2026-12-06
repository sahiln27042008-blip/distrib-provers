---- MODULE RivalSastbenchFixed ----
EXTENDS Naturals
VARIABLES trajectoryAborted, retries

Init == trajectoryAborted = FALSE /\ retries = 0

RetryTransient503 ==
  /\ retries < 2
  /\ retries' = retries + 1
  /\ UNCHANGED trajectoryAborted

Recover ==
  /\ retries = 2
  /\ UNCHANGED <<trajectoryAborted, retries>>

Next == RetryTransient503 \/ Recover
Spec == Init /\ [][Next]_<<trajectoryAborted, retries>>
SurvivesTransient503 == trajectoryAborted = FALSE
====
