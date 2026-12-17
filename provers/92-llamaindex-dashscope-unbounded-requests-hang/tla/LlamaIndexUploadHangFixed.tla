---- MODULE LlamaIndexUploadHangFixed ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = TRUE
SendUpload == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
FailFast == state = "waiting" /\ hasTimeout = TRUE /\ state' = "bounded_error" /\ UNCHANGED hasTimeout
Done == state = "bounded_error" /\ UNCHANGED vars
Next == SendUpload \/ FailFast \/ Done
Spec == Init /\ [][Next]_vars
BoundedReaderUpload == state # "hung"
====
