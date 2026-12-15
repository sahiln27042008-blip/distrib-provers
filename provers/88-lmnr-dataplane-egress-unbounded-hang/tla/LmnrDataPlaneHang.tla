---- MODULE LmnrDataPlaneHang ----
EXTENDS Naturals

VARIABLES status

vars == << status >>

Init == status = "IDLE"

StallSocket ==
  /\ status = "IDLE"
  /\ status' = "BLOCKED_FOREVER"

CommitOk ==
  /\ status = "IDLE"
  /\ status' = "COMMITTED"

Stutter ==
  /\ status \in {"COMMITTED", "BLOCKED_FOREVER"}
  /\ UNCHANGED vars

Next == StallSocket \/ CommitOk \/ Stutter

BoundedDataPlaneIngest == (status /= "BLOCKED_FOREVER")

====
