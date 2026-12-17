---- MODULE DaggerExportHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
SendExport == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == SendExport \/ Hang
Spec == Init /\ [][Next]_vars
BoundedCloudExport == state # "hung"
====
