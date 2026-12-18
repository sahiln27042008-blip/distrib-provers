---- MODULE ComposioTriggerForwardHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
ForwardWebhook == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == ForwardWebhook \/ Hang
Spec == Init /\ [][Next]_vars
BoundedTriggerForward == state # "hung"
====
