---- MODULE NodeLifecycle ----
EXTENDS Integers

VARIABLES
  allNodesUnhealthy, \* TRUE when cluster enters full disruption (all zones unhealthy)
  disruptionMode,    \* "normal" | "full_disruption"
  limiterRate,       \* 1 = active, 0 = stopped by SwapLimiter(0)
  taintQueued,       \* TRUE when processTaintBaseEviction enqueues node (L772)
  tainterInFlight,   \* "idle" | "has_popped" (doNoExecuteTaintingPass L628-659)
  nodeTainted        \* TRUE if NoExecute taint is present on Node in API server

vars == <<allNodesUnhealthy, disruptionMode, limiterRate, taintQueued, tainterInFlight, nodeTainted>>

Init ==
  /\ allNodesUnhealthy = TRUE
  /\ disruptionMode = "normal"
  /\ limiterRate = 1
  /\ taintQueued = FALSE
  /\ tainterInFlight = "idle"
  /\ nodeTainted = FALSE

\* monitorNodeHealth -> processTaintBaseEviction (L772) enqueues node before handleDisruption runs (L798)
EnqueueTaint ==
  /\ taintQueued = FALSE
  /\ taintQueued' = TRUE
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, tainterInFlight, nodeTainted>>

\* Background doNoExecuteTaintingPass (L628) pops node while limiterRate > 0
TainterPop ==
  /\ taintQueued = TRUE
  /\ limiterRate > 0
  /\ tainterInFlight = "idle"
  /\ taintQueued' = FALSE
  /\ tainterInFlight' = "has_popped"
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, nodeTainted>>

\* handleDisruption (L1098-1114) enters master disruption mode, clears taints, sets SwapLimiter(0)
HandleFullDisruption ==
  /\ allNodesUnhealthy = TRUE
  /\ disruptionMode = "normal"
  /\ disruptionMode' = "full_disruption"
  /\ nodeTainted' = FALSE
  /\ limiterRate' = 0
  /\ UNCHANGED <<allNodesUnhealthy, taintQueued, tainterInFlight>>

\* In-flight SwapNodeControllerTaint (L659) commits NoExecute taint without fencing against disruptionMode
TainterCommit ==
  /\ tainterInFlight = "has_popped"
  /\ tainterInFlight' = "idle"
  /\ nodeTainted' = TRUE
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, taintQueued>>

Idle ==
  /\ disruptionMode = "full_disruption"
  /\ tainterInFlight = "idle"
  /\ UNCHANGED vars

Next ==
  \/ EnqueueTaint
  \/ TainterPop
  \/ HandleFullDisruption
  \/ TainterCommit
  \/ Idle

Spec == Init /\ [][Next]_vars

\* Safety property: once master disruption mode is active, no node should hold a NoExecute taint
NoTaintDuringFullDisruption ==
  (disruptionMode = "full_disruption") => (nodeTainted = FALSE)

====
