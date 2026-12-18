---- MODULE KlavisCoinbaseHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
CallCoinbase == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == CallCoinbase \/ Hang
Spec == Init /\ [][Next]_vars
BoundedCoinbaseRequest == state # "hung"
====
