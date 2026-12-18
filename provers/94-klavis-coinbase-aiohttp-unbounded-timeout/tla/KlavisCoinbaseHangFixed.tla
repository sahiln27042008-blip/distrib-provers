---- MODULE KlavisCoinbaseHangFixed ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = TRUE
CallCoinbase == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
FailFast == state = "waiting" /\ hasTimeout = TRUE /\ state' = "bounded_error" /\ UNCHANGED hasTimeout
Done == state = "bounded_error" /\ UNCHANGED vars
Next == CallCoinbase \/ FailFast \/ Done
Spec == Init /\ [][Next]_vars
BoundedCoinbaseRequest == state # "hung"
====
