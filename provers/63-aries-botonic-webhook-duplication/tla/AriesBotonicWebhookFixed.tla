---- MODULE AriesBotonicWebhookFixed ----
EXTENDS Naturals
VARIABLES delivered, hung, seenKey, timedOut

Init ==
  /\ delivered = 0
  /\ hung = FALSE
  /\ seenKey = FALSE
  /\ timedOut = FALSE

DeliverWithIdempotencyKey ==
  /\ seenKey = FALSE
  /\ seenKey' = TRUE
  /\ delivered' = delivered + 1
  /\ UNCHANGED <<hung, timedOut>>

RetryDeduplicated ==
  /\ seenKey = TRUE
  /\ UNCHANGED <<delivered, hung, seenKey, timedOut>>

BoundedAxiosTimeout ==
  /\ timedOut' = TRUE
  /\ UNCHANGED <<delivered, hung, seenKey>>

Next == DeliverWithIdempotencyKey \/ RetryDeduplicated \/ BoundedAxiosTimeout
Spec == Init /\ [][Next]_<<delivered, hung, seenKey, timedOut>>
SingleDeliveryAndBounded == delivered <= 1 /\ hung = FALSE
====
