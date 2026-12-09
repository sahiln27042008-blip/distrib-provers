---- MODULE FormalHang ----
EXTENDS Integers

VARIABLES state, dropped, waited

Init ==
  /\ state = "IDLE"
  /\ dropped = FALSE
  /\ waited = 0

Send ==
  /\ state = "IDLE"
  /\ state' = "IN_FLIGHT"
  /\ UNCHANGED <<dropped, waited>>

DropPacket ==
  /\ state = "IN_FLIGHT"
  /\ dropped' = TRUE
  /\ state' = "WAITING"
  /\ UNCHANGED waited

TickInfinite ==
  /\ state = "WAITING"
  /\ dropped = TRUE
  /\ waited < 5
  /\ waited' = waited + 1
  /\ UNCHANGED <<state, dropped>>

Next == Send \/ DropPacket \/ TickInfinite

BoundedCompletion == ~(state = "WAITING" /\ waited >= 3)
====
