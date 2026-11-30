---- MODULE NodeLifecycleFixed ----
EXTENDS Integers

VARIABLES
  allNodesUnhealthy,
  disruptionMode,
  limiterRate,
  taintQueued,
  tainterInFlight,
  nodeTainted,
  disruptionEpoch    \* Monotonic epoch incremented on HandleFullDisruption

vars == <<allNodesUnhealthy, disruptionMode, limiterRate, taintQueued, tainterInFlight, nodeTainted, disruptionEpoch>>

Init ==
  /\ allNodesUnhealthy = TRUE
  /\ disruptionMode = "normal"
  /\ limiterRate = 1
  /\ taintQueued = FALSE
  /\ tainterInFlight = "idle"
  /\ nodeTainted = FALSE
  /\ disruptionEpoch = 0

EnqueueTaint ==
  /\ taintQueued = FALSE
  /\ disruptionMode = "normal"
  /\ taintQueued' = TRUE
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, tainterInFlight, nodeTainted, disruptionEpoch>>

TainterPop ==
  /\ taintQueued = TRUE
  /\ limiterRate > 0
  /\ tainterInFlight = "idle"
  /\ taintQueued' = FALSE
  /\ tainterInFlight' = "has_popped"
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, nodeTainted, disruptionEpoch>>

HandleFullDisruption ==
  /\ allNodesUnhealthy = TRUE
  /\ disruptionMode = "normal"
  /\ disruptionMode' = "full_disruption"
  /\ nodeTainted' = FALSE
  /\ limiterRate' = 0
  /\ taintQueued' = FALSE
  /\ disruptionEpoch' = disruptionEpoch + 1
  /\ UNCHANGED <<allNodesUnhealthy, tainterInFlight>>

\* Patched commit: SwapNodeControllerTaint checks disruptionMode/epoch (fenced) before applying taint
TainterCommitFenced ==
  /\ tainterInFlight = "has_popped"
  /\ tainterInFlight' = "idle"
  /\ IF disruptionMode = "normal" /\ limiterRate > 0
     THEN nodeTainted' = TRUE
     ELSE nodeTainted' = nodeTainted
  /\ UNCHANGED <<allNodesUnhealthy, disruptionMode, limiterRate, taintQueued, disruptionEpoch>>

Idle ==
  /\ disruptionMode = "full_disruption"
  /\ tainterInFlight = "idle"
  /\ UNCHANGED vars

Next ==
  \/ EnqueueTaint
  \/ TainterPop
  \/ HandleFullDisruption
  \/ TainterCommitFenced
  \/ Idle

Spec == Init /\ [][Next]_vars

NoTaintDuringFullDisruption ==
  (disruptionMode = "full_disruption") => (nodeTainted = FALSE)

====
