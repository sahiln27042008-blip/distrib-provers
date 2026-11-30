---- MODULE StatusManager404Fixed ----
EXTENDS Integers

CONSTANTS Max404Calls

VARIABLES
  serverPodExists,
  hasLocalStatus,
  apiStatusVersion,
  localVersion,
  getCalls404

vars == <<serverPodExists, hasLocalStatus, apiStatusVersion, localVersion, getCalls404>>

Init ==
  /\ serverPodExists = TRUE
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion = 0
  /\ localVersion = 1
  /\ getCalls404 = 0

ServerDeletePod ==
  /\ serverPodExists = TRUE
  /\ serverPodExists' = FALSE
  /\ UNCHANGED <<hasLocalStatus, apiStatusVersion, localVersion, getCalls404>>

\* Patched syncPod: on 404 NotFound (when pod is gone on server), clear local podStatuses entry
SyncTick404Fixed ==
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion < localVersion
  /\ serverPodExists = FALSE
  /\ getCalls404 < Max404Calls + 2
  /\ getCalls404' = getCalls404 + 1
  /\ hasLocalStatus' = FALSE
  /\ UNCHANGED <<serverPodExists, apiStatusVersion, localVersion>>

SyncTickSuccess ==
  /\ hasLocalStatus = TRUE
  /\ apiStatusVersion < localVersion
  /\ serverPodExists = TRUE
  /\ apiStatusVersion' = localVersion
  /\ UNCHANGED <<serverPodExists, hasLocalStatus, localVersion, getCalls404>>

Idle ==
  /\ (hasLocalStatus = FALSE \/ apiStatusVersion = localVersion)
  /\ UNCHANGED vars

Next ==
  \/ ServerDeletePod
  \/ SyncTick404Fixed
  \/ SyncTickSuccess
  \/ Idle

Spec == Init /\ [][Next]_vars

Bounded404Retries == getCalls404 <= 1

====
