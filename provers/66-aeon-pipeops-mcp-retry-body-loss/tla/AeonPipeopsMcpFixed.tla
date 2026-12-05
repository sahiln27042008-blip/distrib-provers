---- MODULE AeonPipeopsMcpFixed ----
EXTENDS Naturals
VARIABLES deploys, brokenRetries, keySeen

Init == deploys = 0 /\ brokenRetries = 0 /\ keySeen = FALSE

DeployWithIdempotencyKey ==
  /\ keySeen = FALSE
  /\ keySeen' = TRUE
  /\ deploys' = deploys + 1
  /\ UNCHANGED brokenRetries

RetryDeduplicated ==
  /\ keySeen = TRUE
  /\ UNCHANGED <<deploys, brokenRetries, keySeen>>

Next == DeployWithIdempotencyKey \/ RetryDeduplicated
Spec == Init /\ [][Next]_<<deploys, brokenRetries, keySeen>>
SingleDeployAndValidRetries == deploys <= 1 /\ brokenRetries = 0
====
