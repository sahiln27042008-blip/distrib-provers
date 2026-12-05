---- MODULE AeonPipeopsMcp ----
EXTENDS Naturals
VARIABLES deploys, brokenRetries

Init == deploys = 0 /\ brokenRetries = 0

PostCommitRstRetryAndAgentRetry ==
  /\ deploys' = deploys + 2
  /\ brokenRetries' = brokenRetries + 3

Next == PostCommitRstRetryAndAgentRetry
Spec == Init /\ [][Next]_<<deploys, brokenRetries>>
SingleDeployAndValidRetries == deploys <= 1 /\ brokenRetries = 0
====
