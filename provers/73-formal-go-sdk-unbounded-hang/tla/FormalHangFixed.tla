---- MODULE FormalHangFixed ----
EXTENDS Integers

CONSTANT MaxTimeoutTicks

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

TickOrTimeout ==
  /\ state = "WAITING"
  /\ IF waited + 1 >= MaxTimeoutTicks
       THEN /\ state' = "TIMED_OUT"
            /\ waited' = MaxTimeoutTicks
       ELSE /\ waited' = waited + 1
            /\ UNCHANGED state
  /\ UNCHANGED dropped

Done ==
  /\ state = "TIMED_OUT"
  /\ UNCHANGED <<state, dropped, waited>>

Next == Send \/ DropPacket \/ TickOrTimeout \/ Done

BoundedCompletion == ~(state = "WAITING" /\ waited >= MaxTimeoutTicks)
====
