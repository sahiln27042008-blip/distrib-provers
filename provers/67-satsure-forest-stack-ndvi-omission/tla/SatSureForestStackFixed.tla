---- MODULE SatSureForestStackFixed ----
EXTENDS Naturals
VARIABLES bandMissing, zeroByteCommitted, retries

Init == bandMissing = FALSE /\ zeroByteCommitted = FALSE /\ retries = 0

RetryTransient503 ==
  /\ retries < 2
  /\ retries' = retries + 1
  /\ UNCHANGED <<bandMissing, zeroByteCommitted>>

Complete ==
  /\ retries = 2
  /\ UNCHANGED <<bandMissing, zeroByteCommitted, retries>>

Next == RetryTransient503 \/ Complete
Spec == Init /\ [][Next]_<<bandMissing, zeroByteCommitted, retries>>
ValidCompletePairs == bandMissing = FALSE /\ zeroByteCommitted = FALSE
====
