---- MODULE InSpaceNovaBridge ----
EXTENDS Naturals
VARIABLES pagesCreated, lostUpdates

Init == pagesCreated = 0 /\ lostUpdates = 0

CreatePostCommitRstRetry == pagesCreated' = pagesCreated + 2 /\ UNCHANGED lostUpdates
ConcurrentPatchOverwrite == lostUpdates' = lostUpdates + 1 /\ UNCHANGED pagesCreated

Next == CreatePostCommitRstRetry \/ ConcurrentPatchOverwrite
Spec == Init /\ [][Next]_<<pagesCreated, lostUpdates>>
NoLostUpdatesOrDuplicates == pagesCreated <= 1 /\ lostUpdates = 0
====
