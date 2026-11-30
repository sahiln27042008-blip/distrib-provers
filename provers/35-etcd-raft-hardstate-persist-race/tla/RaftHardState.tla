---- MODULE RaftHardState ----
EXTENDS Integers, FiniteSets

CONSTANTS Servers

VARIABLES
  term,
  votedFor,
  persistedVote,
  votesSent,     \* [Servers -> SUBSET Servers] votes sent over network before HardState persisted
  state          \* [Servers -> {"Follower", "Candidate", "Leader"}]

vars == <<term, votedFor, persistedVote, votesSent, state>>

Init ==
  /\ term = [s \in Servers |-> 1]
  /\ votedFor = [s \in Servers |-> "none"]
  /\ persistedVote = [s \in Servers |-> "none"]
  /\ votesSent = [s \in Servers |-> {}]
  /\ state = [s \in Servers |-> "Follower"]

\* Buggy Ready handling: node votes for candidate and sends vote message BEFORE PersistHardState
VoteAndSendBeforePersist(voter, cand) ==
  /\ votedFor[voter] = "none"
  /\ votedFor' = [votedFor EXCEPT ![voter] = cand]
  /\ votesSent' = [votesSent EXCEPT ![cand] = @ \cup {voter}]
  /\ UNCHANGED <<term, persistedVote, state>>

\* Crash before HardState was persisted: volatile votedFor resets to persistedVote ("none")
CrashAndRecover(s) ==
  /\ votedFor[s] /= persistedVote[s]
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
  \/ \E v, c \in Servers : VoteAndSendBeforePersist(v, c)
  \/ \E s \in Servers : CrashAndRecover(s) \/ BecomeLeader(s)
  \/ Idle

Spec == Init /\ [][Next]_vars

ElectionSafety ==
  \A s1, s2 \in Servers :
    (state[s1] = "Leader" /\ state[s2] = "Leader" /\ term[s1] = term[s2]) => s1 = s2

====
