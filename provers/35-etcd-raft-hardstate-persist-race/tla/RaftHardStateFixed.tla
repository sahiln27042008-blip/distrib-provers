---- MODULE RaftHardStateFixed ----
EXTENDS Integers, FiniteSets

CONSTANTS Servers

VARIABLES
  term,
  votedFor,
  persistedVote,
  votesSent,
  state

vars == <<term, votedFor, persistedVote, votesSent, state>>

Init ==
  /\ term = [s \in Servers |-> 1]
  /\ votedFor = [s \in Servers |-> "none"]
  /\ persistedVote = [s \in Servers |-> "none"]
  /\ votesSent = [s \in Servers |-> {}]
  /\ state = [s \in Servers |-> "Follower"]

\* Patched Ready contract: PersistHardState MUST complete before SendMessages
VoteAndPersist(voter, cand) ==
  /\ votedFor[voter] = "none"
  /\ votedFor' = [votedFor EXCEPT ![voter] = cand]
  /\ persistedVote' = [persistedVote EXCEPT ![voter] = cand]
  /\ votesSent' = [votesSent EXCEPT ![cand] = @ \cup {voter}]
  /\ UNCHANGED <<term, state>>

CrashAndRecover(s) ==
  /\ votedFor' = [votedFor EXCEPT ![s] = persistedVote[s]]
  /\ UNCHANGED <<term, persistedVote, votesSent, state>>

BecomeLeader(cand) ==
  /\ Cardinality(votesSent[cand]) >= 2
  /\ state' = [state EXCEPT ![cand] = "Leader"]
  /\ UNCHANGED <<term, votedFor, persistedVote, votesSent>>

Idle ==
  /\ \E s \in Servers : state[s] = "Leader"
  /\ UNCHANGED vars

Next ==
  \/ \E v, c \in Servers : VoteAndPersist(v, c)
  \/ \E s \in Servers : CrashAndRecover(s) \/ BecomeLeader(s)
  \/ Idle

Spec == Init /\ [][Next]_vars

ElectionSafety ==
  \A s1, s2 \in Servers :
    (state[s1] = "Leader" /\ state[s2] = "Leader" /\ term[s1] = term[s2]) => s1 = s2

====
