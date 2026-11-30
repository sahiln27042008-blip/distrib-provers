---- MODULE LessorFailover_TTrace_1796044619 ----
EXTENDS Sequences, TLCExt, Toolbox, LessorFailover, Naturals, TLC

_expression ==
    LET LessorFailover_TEExpression == INSTANCE LessorFailover_TEExpression
    IN LessorFailover_TEExpression!expression
----

_trace ==
    LET LessorFailover_TETrace == INSTANCE LessorFailover_TETrace
    IN LessorFailover_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        raftTerm = (2)
        /\
        staleRevoked = (TRUE)
        /\
        leader1RevokePend = (FALSE)
        /\
        leaseAlive = (FALSE)
        /\
        renewedInTerm2 = (TRUE)
    )
----

_init ==
    /\ staleRevoked = _TETrace[1].staleRevoked
    /\ raftTerm = _TETrace[1].raftTerm
    /\ leader1RevokePend = _TETrace[1].leader1RevokePend
    /\ leaseAlive = _TETrace[1].leaseAlive
    /\ renewedInTerm2 = _TETrace[1].renewedInTerm2
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ staleRevoked  = _TETrace[i].staleRevoked
        /\ staleRevoked' = _TETrace[j].staleRevoked
        /\ raftTerm  = _TETrace[i].raftTerm
        /\ raftTerm' = _TETrace[j].raftTerm
        /\ leader1RevokePend  = _TETrace[i].leader1RevokePend
        /\ leader1RevokePend' = _TETrace[j].leader1RevokePend
        /\ leaseAlive  = _TETrace[i].leaseAlive
        /\ leaseAlive' = _TETrace[j].leaseAlive
        /\ renewedInTerm2  = _TETrace[i].renewedInTerm2
        /\ renewedInTerm2' = _TETrace[j].renewedInTerm2

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LessorFailover_TTrace_1796044619.json", _TETrace)

=============================================================================

 Note that you can extract this module `LessorFailover_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LessorFailover_TEExpression.tla` file takes precedence 
  over the module `LessorFailover_TEExpression` below).

---- MODULE LessorFailover_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, LessorFailover, Naturals, TLC

expression == 
    [
        \* To hide variables of the `LessorFailover` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        staleRevoked |-> staleRevoked
        ,raftTerm |-> raftTerm
        ,leader1RevokePend |-> leader1RevokePend
        ,leaseAlive |-> leaseAlive
        ,renewedInTerm2 |-> renewedInTerm2
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_staleRevokedUnchanged |-> staleRevoked = staleRevoked'
        
        \* Format the `staleRevoked` variable as Json value.
        \* ,_staleRevokedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(staleRevoked)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_staleRevokedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].staleRevoked # _TETrace[s-1].staleRevoked
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE LessorFailover_TETrace ----
\*EXTENDS IOUtils, LessorFailover, TLC
\*
\*trace == IODeserialize("LessorFailover_TTrace_1796044619.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LessorFailover_TETrace ----
EXTENDS LessorFailover, TLC

trace == 
    <<
    ([raftTerm |-> 1,staleRevoked |-> FALSE,leader1RevokePend |-> FALSE,leaseAlive |-> TRUE,renewedInTerm2 |-> FALSE]),
    ([raftTerm |-> 1,staleRevoked |-> FALSE,leader1RevokePend |-> TRUE,leaseAlive |-> TRUE,renewedInTerm2 |-> FALSE]),
    ([raftTerm |-> 2,staleRevoked |-> FALSE,leader1RevokePend |-> TRUE,leaseAlive |-> TRUE,renewedInTerm2 |-> TRUE]),
    ([raftTerm |-> 2,staleRevoked |-> TRUE,leader1RevokePend |-> FALSE,leaseAlive |-> FALSE,renewedInTerm2 |-> TRUE])
    >>
----


=============================================================================

---- CONFIG LessorFailover_TTrace_1796044619 ----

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
\* Generated on Mon Nov 30 18:47:00 IST 2026