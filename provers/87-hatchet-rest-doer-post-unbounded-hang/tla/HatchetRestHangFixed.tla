---- MODULE HatchetRestHangFixed ----
EXTENDS Naturals

VARIABLES state, packetDropped

vars == << state, packetDropped >>

Init ==
  /\ state = "IDLE"
  /\ packetDropped = FALSE

DropPacket ==
  /\ state = "IDLE"
  /\ packetDropped' = TRUE
  /\ state' = "TIMED_OUT"

CompleteOk ==
  /\ state = "IDLE"
  /\ packetDropped' = FALSE
  /\ state' = "DONE"

DoneStutter ==
  /\ state \in {"DONE", "TIMED_OUT"}
  /\ UNCHANGED vars

Next == DropPacket \/ CompleteOk \/ DoneStutter

BoundedRestMutation == (state /= "WAITING")

====
