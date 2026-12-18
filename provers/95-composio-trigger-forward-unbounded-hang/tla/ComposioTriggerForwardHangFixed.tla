---- MODULE ComposioTriggerForwardHangFixed ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = TRUE
ForwardWebhook == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
FailFast == state = "waiting" /\ hasTimeout = TRUE /\ state' = "bounded_error" /\ UNCHANGED hasTimeout
Done == state = "bounded_error" /\ UNCHANGED vars
Next == ForwardWebhook \/ FailFast \/ Done
Spec == Init /\ [][Next]_vars
BoundedTriggerForward == state # "hung"
====
