---- MODULE DaggerExportHangFixed ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = TRUE
SendExport == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
FailFast == state = "waiting" /\ hasTimeout = TRUE /\ state' = "bounded_error" /\ UNCHANGED hasTimeout
Done == state = "bounded_error" /\ UNCHANGED vars
Next == SendExport \/ FailFast \/ Done
Spec == Init /\ [][Next]_vars
BoundedCloudExport == state # "hung"
====
