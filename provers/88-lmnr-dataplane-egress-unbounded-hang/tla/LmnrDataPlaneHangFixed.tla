---- MODULE LmnrDataPlaneHangFixed ----
EXTENDS Naturals

VARIABLES status

vars == << status >>

Init == status = "IDLE"

StallSocket ==
  /\ status = "IDLE"
  /\ status' = "TIMED_OUT"

CommitOk ==
  /\ status = "IDLE"
  /\ status' = "COMMITTED"

Stutter ==
  /\ status \in {"COMMITTED", "TIMED_OUT"}
  /\ UNCHANGED vars

Next == StallSocket \/ CommitOk \/ Stutter

BoundedDataPlaneIngest == (status /= "BLOCKED_FOREVER")

====
