---- MODULE OnyxNodewatchHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
PollNode == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == PollNode \/ Hang
Spec == Init /\ [][Next]_vars
BoundedNodewatchPoll == state # "hung"
====
