---- MODULE Mem0PingHangFixed ----
EXTENDS Naturals

VARIABLES state, hasTimeout, socketStalled

vars == <<state, hasTimeout, socketStalled>>

Init ==
  /\ state = "init"
  /\ hasTimeout = TRUE
  /\ socketStalled = TRUE

SendPing ==
  /\ state = "init"
  /\ state' = "waiting_ping"
  /\ UNCHANGED <<hasTimeout, socketStalled>>

TimeoutFailFast ==
  /\ state = "waiting_ping"
  /\ hasTimeout = TRUE
  /\ state' = "bounded_error"
  /\ UNCHANGED <<hasTimeout, socketStalled>>

Done ==
  /\ state = "bounded_error"
  /\ UNCHANGED vars

Next == SendPing \/ TimeoutFailFast \/ Done

Spec == Init /\ [][Next]_vars

BoundedClientInit == state # "hung"
====
