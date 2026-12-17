---- MODULE CoderHookRetry ----
EXTENDS Naturals
VARIABLES deliveries, attempts, responseLost
vars == <<deliveries, attempts, responseLost>>
Init == deliveries = 0 /\ attempts = 0 /\ responseLost = FALSE
Attempt1 == attempts = 0 /\ deliveries' = deliveries + 1 /\ attempts' = 1 /\ responseLost' = TRUE
RetryWithoutKey == attempts = 1 /\ responseLost = TRUE /\ deliveries' = deliveries + 1 /\ attempts' = 2 /\ UNCHANGED responseLost
Next == Attempt1 \/ RetryWithoutKey
Spec == Init /\ [][Next]_vars
AtMostOneHookDelivery == deliveries <= 1
====
