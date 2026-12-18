---- MODULE RestateMcpFetchHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
SendMcpCall == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == SendMcpCall \/ Hang
Spec == Init /\ [][Next]_vars
BoundedMcpFetch == state # "hung"
====
