---- MODULE AriesBotonicWebhook ----
EXTENDS Naturals
VARIABLES delivered, hung

Init == delivered = 0 /\ hung = FALSE

PostCommitRstAndRetry == delivered' = delivered + 2 /\ UNCHANGED hung
StallWithoutTimeout == hung' = TRUE /\ UNCHANGED delivered

Next == PostCommitRstAndRetry \/ StallWithoutTimeout
Spec == Init /\ [][Next]_<<delivered, hung>>
SingleDeliveryAndBounded == delivered <= 1 /\ hung = FALSE
====
