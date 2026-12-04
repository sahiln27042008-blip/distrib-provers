---- MODULE OutpostLeaseSkewFixed_TTrace_1796390003 ----
EXTENDS Sequences, TLCExt, OutpostLeaseSkewFixed, Toolbox, Naturals, TLC

_expression ==
    LET OutpostLeaseSkewFixed_TEExpression == INSTANCE OutpostLeaseSkewFixed_TEExpression
    IN OutpostLeaseSkewFixed_TEExpression!expression
----

_trace ==
    LET OutpostLeaseSkewFixed_TETrace == INSTANCE OutpostLeaseSkewFixed_TETrace
    IN OutpostLeaseSkewFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        leaderA = (FALSE)
        /\
        activeEpochA = (1)
        /\
        leaderB = (TRUE)
        /\
        activeEpochB = (2)
        /\
        epoch = (2)
        /\
        leaseHolder = ("B")
    )
----

_init ==
    /\ epoch = _TETrace[1].epoch
    /\ leaderA = _TETrace[1].leaderA
    /\ leaderB = _TETrace[1].leaderB
    /\ leaseHolder = _TETrace[1].leaseHolder
    /\ activeEpochA = _TETrace[1].activeEpochA
    /\ activeEpochB = _TETrace[1].activeEpochB
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ epoch  = _TETrace[i].epoch
        /\ epoch' = _TETrace[j].epoch
        /\ leaderA  = _TETrace[i].leaderA
        /\ leaderA' = _TETrace[j].leaderA
        /\ leaderB  = _TETrace[i].leaderB
        /\ leaderB' = _TETrace[j].leaderB
        /\ leaseHolder  = _TETrace[i].leaseHolder
        /\ leaseHolder' = _TETrace[j].leaseHolder
        /\ activeEpochA  = _TETrace[i].activeEpochA
        /\ activeEpochA' = _TETrace[j].activeEpochA
        /\ activeEpochB  = _TETrace[i].activeEpochB
        /\ activeEpochB' = _TETrace[j].activeEpochB

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("OutpostLeaseSkewFixed_TTrace_1796390003.json", _TETrace)

=============================================================================

 Note that you can extract this module `OutpostLeaseSkewFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `OutpostLeaseSkewFixed_TEExpression.tla` file takes precedence 
  over the module `OutpostLeaseSkewFixed_TEExpression` below).

---- MODULE OutpostLeaseSkewFixed_TEExpression ----
EXTENDS Sequences, TLCExt, OutpostLeaseSkewFixed, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `OutpostLeaseSkewFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        epoch |-> epoch
        ,leaderA |-> leaderA
        ,leaderB |-> leaderB
        ,leaseHolder |-> leaseHolder
        ,activeEpochA |-> activeEpochA
        ,activeEpochB |-> activeEpochB
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_epochUnchanged |-> epoch = epoch'
        
        \* Format the `epoch` variable as Json value.
        \* ,_epochJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(epoch)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_epochModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].epoch # _TETrace[s-1].epoch
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE OutpostLeaseSkewFixed_TETrace ----
\*EXTENDS IOUtils, OutpostLeaseSkewFixed, TLC
\*
\*trace == IODeserialize("OutpostLeaseSkewFixed_TTrace_1796390003.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE OutpostLeaseSkewFixed_TETrace ----
EXTENDS OutpostLeaseSkewFixed, TLC

trace == 
    <<
    ([leaderA |-> TRUE,activeEpochA |-> 1,leaderB |-> FALSE,activeEpochB |-> 0,epoch |-> 1,leaseHolder |-> "A"]),
    ([leaderA |-> FALSE,activeEpochA |-> 1,leaderB |-> TRUE,activeEpochB |-> 2,epoch |-> 2,leaseHolder |-> "B"])
    >>
----


=============================================================================

---- CONFIG OutpostLeaseSkewFixed_TTrace_1796390003 ----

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
\* Generated on Fri Dec 04 18:43:25 IST 2026