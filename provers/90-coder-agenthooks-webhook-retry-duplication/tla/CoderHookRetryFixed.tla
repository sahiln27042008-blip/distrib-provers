---- MODULE CoderHookRetryFixed ----
EXTENDS Naturals
VARIABLES deliveries, attempts, keyRecorded, responseLost
vars == <<deliveries, attempts, keyRecorded, responseLost>>
Init == deliveries = 0 /\ attempts = 0 /\ keyRecorded = FALSE /\ responseLost = FALSE
Attempt1 == attempts = 0 /\ keyRecorded = FALSE /\ deliveries' = deliveries + 1 /\ attempts' = 1 /\ keyRecorded' = TRUE /\ responseLost' = TRUE
RetryDedup == attempts = 1 /\ responseLost = TRUE /\ keyRecorded = TRUE /\ attempts' = 2 /\ UNCHANGED <<deliveries, keyRecorded, responseLost>>
Done == attempts = 2 /\ UNCHANGED vars
Next == Attempt1 \/ RetryDedup \/ Done
Spec == Init /\ [][Next]_vars
AtMostOneHookDelivery == deliveries <= 1
====
