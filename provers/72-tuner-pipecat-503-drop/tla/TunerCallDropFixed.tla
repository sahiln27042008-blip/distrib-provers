---- MODULE TunerCallDropFixed ----
EXTENDS Integers

VARIABLES attempt, status, delivered, recordingIssued

Init ==
    /\ attempt = 0
    /\ status = "pending"
    /\ delivered = FALSE
    /\ recordingIssued = FALSE

RetryTransient ==
    /\ status = "pending"
    /\ attempt < 2
    /\ attempt' = attempt + 1
    /\ IF attempt' = 1 THEN
           /\ status' = "pending"
           /\ UNCHANGED <<delivered, recordingIssued>>
       ELSE
           /\ status' = "committed"
           /\ delivered' = TRUE
           /\ recordingIssued' = TRUE

Next ==
    \/ RetryTransient
    \/ UNCHANGED <<attempt, status, delivered, recordingIssued>>

SurvivesTransient503 == attempt = 2 => (delivered = TRUE /\ recordingIssued = TRUE)
====
