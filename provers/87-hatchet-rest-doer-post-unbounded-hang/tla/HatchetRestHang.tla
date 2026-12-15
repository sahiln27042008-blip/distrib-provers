---- MODULE HatchetRestHang ----
EXTENDS Naturals

VARIABLES state, packetDropped

vars == << state, packetDropped >>

Init ==
  /\ state = "IDLE"
  /\ packetDropped = FALSE

DropPacket ==
  /\ state = "IDLE"
  /\ packetDropped' = TRUE
  /\ state' = "WAITING"

CompleteOk ==
  /\ state = "IDLE"
  /\ packetDropped' = FALSE
  /\ state' = "DONE"

\* Buggy RestDoer.Do: POST bypasses headerTimeoutInner and uses &http.Client{} (Timeout: 0)
WaitForever ==
  /\ state = "WAITING"
  /\ UNCHANGED << state, packetDropped >>

DoneStutter ==
  /\ state = "DONE"
  /\ UNCHANGED vars

Next == DropPacket \/ CompleteOk \/ WaitForever \/ DoneStutter

BoundedRestMutation == (state /= "WAITING")

====
