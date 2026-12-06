---- MODULE RivalSastbench ----
EXTENDS Naturals
VARIABLES trajectoryAborted

Init == trajectoryAborted = FALSE

Transient503WithoutRetry == trajectoryAborted' = TRUE

Next == Transient503WithoutRetry
Spec == Init /\ [][Next]_trajectoryAborted
SurvivesTransient503 == trajectoryAborted = FALSE
====
