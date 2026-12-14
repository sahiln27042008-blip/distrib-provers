---- MODULE Mem0PingHang ----
EXTENDS Naturals

VARIABLES state, hasTimeout, socketStalled

vars == <<state, hasTimeout, socketStalled>>

Init ==
  /\ state = "init"
  /\ hasTimeout = FALSE
  /\ socketStalled = TRUE

SendPing ==
  /\ state = "init"
  /\ state' = "waiting_ping"
  /\ UNCHANGED <<hasTimeout, socketStalled>>

HangForever ==
  /\ state = "waiting_ping"
  /\ socketStalled = TRUE
  /\ hasTimeout = FALSE
  /\ state' = "hung"
  /\ UNCHANGED <<hasTimeout, socketStalled>>

Next == SendPing \/ HangForever

Spec == Init /\ [][Next]_vars

BoundedClientInit == state # "hung"
====
