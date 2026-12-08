---- MODULE TunerCallDrop ----
EXTENDS Integers

VARIABLES status, delivered, recordingIssued

Init ==
    /\ status = "pending"
    /\ delivered = FALSE
    /\ recordingIssued = FALSE

Transient503 ==
    /\ status = "pending"
    /\ status' = "dropped"
    /\ UNCHANGED <<delivered, recordingIssued>>

Next ==
    \/ Transient503
    \/ UNCHANGED <<status, delivered, recordingIssued>>

SurvivesTransient503 == status = "dropped" => delivered = TRUE
====
