---- MODULE TaskadeMcpHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
CallTool == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == CallTool \/ Hang
Spec == Init /\ [][Next]_vars
BoundedMcpToolCall == state # "hung"
====
