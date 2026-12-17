---- MODULE LlamaIndexUploadHang ----
EXTENDS Naturals
VARIABLES state, hasTimeout
vars == <<state, hasTimeout>>
Init == state = "idle" /\ hasTimeout = FALSE
SendUpload == state = "idle" /\ state' = "waiting" /\ UNCHANGED hasTimeout
Hang == state = "waiting" /\ hasTimeout = FALSE /\ state' = "hung" /\ UNCHANGED hasTimeout
Next == SendUpload \/ Hang
Spec == Init /\ [][Next]_vars
BoundedReaderUpload == state # "hung"
====
