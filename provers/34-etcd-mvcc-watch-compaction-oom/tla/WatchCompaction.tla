---- MODULE WatchCompaction ----
EXTENDS Integers

VARIABLES
  currentRev,
  compactMainRev,
  watcherMinRev,
  chFull,
  compactedSent,
  victimBacklog,
  silentGap

vars == <<currentRev, compactMainRev, watcherMinRev, chFull, compactedSent, victimBacklog, silentGap>>

Init ==
  /\ currentRev = 1
  /\ compactMainRev = 1
  /\ watcherMinRev = 1
  /\ chFull = TRUE
  /\ compactedSent = FALSE
  /\ victimBacklog = 0
  /\ silentGap = FALSE

CompactAdvance ==
  /\ compactMainRev < 3
  /\ currentRev' = 3
  /\ compactMainRev' = 3
  /\ UNCHANGED <<watcherMinRev, chFull, compactedSent, victimBacklog, silentGap>>

\* syncWatchers (watchable_store.go:371-376) skips watcher if w.minRev < compactionRev and w.ch is full,
\* or advances w.minRev past un-notified events on victim backlog
SyncWatchersStep ==
  /\ watcherMinRev < compactMainRev
  /\ chFull = TRUE
  /\ victimBacklog < 3
  /\ victimBacklog' = victimBacklog + 1
  /\ silentGap' = IF victimBacklog >= 1 THEN TRUE ELSE silentGap
  /\ UNCHANGED <<currentRev, compactMainRev, watcherMinRev, chFull, compactedSent>>

Idle ==
  /\ victimBacklog = 3
  /\ UNCHANGED vars

Next ==
  \/ CompactAdvance
  \/ SyncWatchersStep
  \/ Idle

Spec == Init /\ [][Next]_vars

BoundedVictimBacklog == victimBacklog <= 1 /\ silentGap = FALSE

====
