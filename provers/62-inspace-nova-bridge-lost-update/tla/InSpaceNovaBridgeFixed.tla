---- MODULE InSpaceNovaBridgeFixed ----
EXTENDS Naturals
VARIABLES pagesCreated, lostUpdates, version, idempotencySeen

Init ==
  /\ pagesCreated = 0
  /\ lostUpdates = 0
  /\ version = 1
  /\ idempotencySeen = FALSE

CreateWithIdempotencyKey ==
  /\ idempotencySeen = FALSE
  /\ idempotencySeen' = TRUE
  /\ pagesCreated' = pagesCreated + 1
  /\ UNCHANGED <<lostUpdates, version>>

RetryWithSameKey ==
  /\ idempotencySeen = TRUE
  /\ UNCHANGED <<pagesCreated, lostUpdates, version, idempotencySeen>>

PatchWithIfMatch ==
  /\ version < 3
  /\ version' = version + 1
  /\ UNCHANGED <<pagesCreated, lostUpdates, idempotencySeen>>

Next == CreateWithIdempotencyKey \/ RetryWithSameKey \/ PatchWithIfMatch
Spec == Init /\ [][Next]_<<pagesCreated, lostUpdates, version, idempotencySeen>>
NoLostUpdatesOrDuplicates == pagesCreated <= 1 /\ lostUpdates = 0
====
