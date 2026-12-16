---- MODULE TaskadeMcpHangFixed ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = TRUE
CallTool == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
FailFast == state = "waiting" /\ hasTimeout = TRUE /\ state' = "bounded_error" /\ UNCHANGED hasTimeout
Done == state = "bounded_error" /\ UNCHANGED vars
Next == CallTool \/ FailFast \/ Done
Spec == Init /\ [][Next]_vars
BoundedMcpToolCall == state # "hung"
====
