---- MODULE StatusManager404 ----
EXTENDS Integers

CONSTANTS Max404Calls

VARIABLES
  serverPodExists,   \* TRUE while Pod exists on API server
  hasLocalStatus,    \* TRUE while podStatuses[uid] is present in kubelet
  apiStatusVersion,  \* 0 until API server update recorded
  localVersion,      \* 1 when SetPodStatus queued an update
  getCalls404        \* Count of 404 Get() calls to API server

vars == <<serverPodExists, hasLocalStatus, apiStatusVersion, localVersion, getCalls404>>

Init ==
  /\ serverPodExists = TRUE
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion = 0
  /\ localVersion = 1
  /\ getCalls404 = 0

\* Pod is deleted on API server before RemoveOrphanedStatuses clears local cache
ServerDeletePod ==
  /\ serverPodExists = TRUE
  /\ serverPodExists' = FALSE
  /\ UNCHANGED <<hasLocalStatus, apiStatusVersion, localVersion, getCalls404>>

\* syncBatch -> needsUpdate (L1470-1474) -> syncPod (L1391-1408)
\* On 404 NotFound (L1395-1402), syncPod returns WITHOUT clearing hasLocalStatus or updating apiStatusVersion!
SyncTick404 ==
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion < localVersion
  /\ serverPodExists = FALSE
  /\ getCalls404 < Max404Calls + 2
  /\ getCalls404' = getCalls404 + 1
  /\ UNCHANGED <<serverPodExists, hasLocalStatus, apiStatusVersion, localVersion>>

\* Normal success path if pod still exists
SyncTickSuccess ==
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion < localVersion
  /\ serverPodExists = TRUE
  /\ apiStatusVersion' = localVersion
  /\ UNCHANGED <<serverPodExists, hasLocalStatus, localVersion, getCalls404>>

Next ==
  \/ ServerDeletePod
  \/ SyncTick404
  \/ SyncTickSuccess

Spec == Init /\ [][Next]_vars

\* BOUNDED invariant: a deleted pod must not cause repeated 404 Get() storm
Bounded404Retries == getCalls404 <= 1

====
