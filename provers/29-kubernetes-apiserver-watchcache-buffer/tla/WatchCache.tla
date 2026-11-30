---- MODULE WatchCache ----
EXTENDS Integers

CONSTANTS BufferCap, MaxRV

VARIABLES
  headRV,       \* Latest RV in cyclic watchCache history
  oldestRV,     \* Oldest RV still retained in cyclic buffer (headRV - BufferCap + 1)
  watcherRV,    \* RV requested by client watcher
  missedEvents, \* TRUE if watcherRV < oldestRV (ring buffer overwrote history)
  relistCount   \* Number of fallback full-list storms triggered

vars == <<headRV, oldestRV, watcherRV, missedEvents, relistCount>>

Init ==
  /\ headRV = 1
  /\ oldestRV = 1
  /\ watcherRV = 1
  /\ missedEvents = FALSE
  /\ relistCount = 0

\* Burst of etcd events advances cyclic buffer (watch_cache.go:247-254)
WriteEvent ==
  /\ headRV < MaxRV
  /\ headRV' = headRV + 1
  /\ oldestRV' = IF headRV + 1 - oldestRV >= BufferCap THEN oldestRV + 1 ELSE oldestRV
  /\ UNCHANGED <<watcherRV, missedEvents, relistCount>>

\* Watcher calls getAllEventsSinceLocked(watcherRV) (watch_cache.go:656)
WatcherPoll ==
  /\ IF watcherRV < oldestRV
     THEN /\ missedEvents' = TRUE
          /\ relistCount' = relistCount + 1
          /\ watcherRV' = headRV
     ELSE IF watcherRV < headRV
     THEN /\ watcherRV' = watcherRV + 1
          /\ UNCHANGED <<missedEvents, relistCount>>
     ELSE UNCHANGED <<watcherRV, missedEvents, relistCount>>
  /\ UNCHANGED <<headRV, oldestRV>>

Next ==
  \/ WriteEvent
  \/ WatcherPoll

Spec == Init /\ [][Next]_vars

\* CONSERVATION: cyclic buffer must not drop events needed by active watcher
NoBufferEvictionMiss == missedEvents = FALSE

====
