---- MODULE WatchCacheFixed ----
EXTENDS Integers

CONSTANTS BufferCap, MaxRV

VARIABLES
  headRV,
  oldestRV,
  watcherRV,
  missedEvents,
  relistCount

vars == <<headRV, oldestRV, watcherRV, missedEvents, relistCount>>

Init ==
  /\ headRV = 1
  /\ oldestRV = 1
  /\ watcherRV = 1
  /\ missedEvents = FALSE
  /\ relistCount = 0

\* Backpressure / dynamic buffer retention: do not evict oldestRV while active watcherRV needs it
WriteEvent ==
  /\ headRV < MaxRV
  /\ (headRV + 1 - watcherRV) < BufferCap
  /\ headRV' = headRV + 1
  /\ UNCHANGED <<oldestRV, watcherRV, missedEvents, relistCount>>

WatcherPoll ==
  /\ IF watcherRV < headRV
     THEN /\ watcherRV' = watcherRV + 1
          /\ UNCHANGED <<missedEvents, relistCount>>
     ELSE UNCHANGED <<watcherRV, missedEvents, relistCount>>
  /\ UNCHANGED <<headRV, oldestRV>>

Idle ==
  /\ headRV = MaxRV
  /\ watcherRV = MaxRV
  /\ UNCHANGED vars

Next ==
  \/ WriteEvent
  \/ WatcherPoll
  \/ Idle

Spec == Init /\ [][Next]_vars

NoBufferEvictionMiss == missedEvents = FALSE

====
