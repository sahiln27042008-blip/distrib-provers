---- MODULE SatSureForestStack ----
EXTENDS Naturals
VARIABLES bandMissing, zeroByteCommitted

Init == bandMissing = FALSE /\ zeroByteCommitted = FALSE

Transient503NoRetry == bandMissing' = TRUE /\ UNCHANGED zeroByteCommitted
Empty200Renamed == zeroByteCommitted' = TRUE /\ UNCHANGED bandMissing

Next == Transient503NoRetry \/ Empty200Renamed
Spec == Init /\ [][Next]_<<bandMissing, zeroByteCommitted>>
ValidCompletePairs == bandMissing = FALSE /\ zeroByteCommitted = FALSE
====
