---- MODULE RaftHardState_TTrace_1796044630 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, RaftHardState

_expression ==
    LET RaftHardState_TEExpression == INSTANCE RaftHardState_TEExpression
    IN RaftHardState_TEExpression!expression
----

_trace ==
    LET RaftHardState_TETrace == INSTANCE RaftHardState_TETrace
    IN RaftHardState_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        persistedVote = ([n1 |-> "none", n2 |-> "none", n3 |-> "none"])
        /\
        votedFor = ([n1 |-> "n2", n2 |-> "n1", n3 |-> "n2"])
        /\
        votesSent = ([n1 |-> {"n1", "n2"}, n2 |-> {"n1", "n3"}, n3 |-> {}])
        /\
        term = ([n1 |-> 1, n2 |-> 1, n3 |-> 1])
        /\
        state = ([n1 |-> "Leader", n2 |-> "Leader", n3 |-> "Follower"])
    )
----

_init ==
    /\ votesSent = _TETrace[1].votesSent
    /\ state = _TETrace[1].state
    /\ term = _TETrace[1].term
    /\ persistedVote = _TETrace[1].persistedVote
    /\ votedFor = _TETrace[1].votedFor
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ votesSent  = _TETrace[i].votesSent
        /\ votesSent' = _TETrace[j].votesSent
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ term  = _TETrace[i].term
        /\ term' = _TETrace[j].term
        /\ persistedVote  = _TETrace[i].persistedVote
        /\ persistedVote' = _TETrace[j].persistedVote
        /\ votedFor  = _TETrace[i].votedFor
        /\ votedFor' = _TETrace[j].votedFor

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("RaftHardState_TTrace_1796044630.json", _TETrace)

=============================================================================

 Note that you can extract this module `RaftHardState_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `RaftHardState_TEExpression.tla` file takes precedence 
  over the module `RaftHardState_TEExpression` below).

---- MODULE RaftHardState_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, RaftHardState

expression == 
    [
        \* To hide variables of the `RaftHardState` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        votesSent |-> votesSent
        ,state |-> state
        ,term |-> term
        ,persistedVote |-> persistedVote
        ,votedFor |-> votedFor
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_votesSentUnchanged |-> votesSent = votesSent'
        
        \* Format the `votesSent` variable as Json value.
        \* ,_votesSentJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(votesSent)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_votesSentModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].votesSent # _TETrace[s-1].votesSent
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE RaftHardState_TETrace ----
\*EXTENDS IOUtils, TLC, RaftHardState
\*
\*trace == IODeserialize("RaftHardState_TTrace_1796044630.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE RaftHardState_TETrace ----
EXTENDS TLC, RaftHardState

trace == 
    <<
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votesSent |-> [n1 |-> {}, n2 |-> {}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n1", n2 |-> "none", n3 |-> "none"],votesSent |-> [n1 |-> {"n1"}, n2 |-> {}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n1", n2 |-> "n1", n3 |-> "none"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n1", n2 |-> "n1", n3 |-> "n2"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {"n3"}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "none", n2 |-> "n1", n3 |-> "n2"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {"n3"}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n2", n2 |-> "n1", n3 |-> "n2"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {"n1", "n3"}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Follower", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n2", n2 |-> "n1", n3 |-> "n2"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {"n1", "n3"}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Leader", n2 |-> "Follower", n3 |-> "Follower"]]),
    ([persistedVote |-> [n1 |-> "none", n2 |-> "none", n3 |-> "none"],votedFor |-> [n1 |-> "n2", n2 |-> "n1", n3 |-> "n2"],votesSent |-> [n1 |-> {"n1", "n2"}, n2 |-> {"n1", "n3"}, n3 |-> {}],term |-> [n1 |-> 1, n2 |-> 1, n3 |-> 1],state |-> [n1 |-> "Leader", n2 |-> "Leader", n3 |-> "Follower"]])
    >>
----


=============================================================================

---- CONFIG RaftHardState_TTrace_1796044630 ----
CONSTANTS
    Servers = { "n1" , "n2" , "n3" }

INVARIANT
    _inv

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Mon Nov 30 18:47:11 IST 2026