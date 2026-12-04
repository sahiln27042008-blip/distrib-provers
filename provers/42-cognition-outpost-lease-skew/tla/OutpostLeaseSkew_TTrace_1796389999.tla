---- MODULE OutpostLeaseSkew_TTrace_1796389999 ----
EXTENDS Sequences, TLCExt, Toolbox, OutpostLeaseSkew, Naturals, TLC

_expression ==
    LET OutpostLeaseSkew_TEExpression == INSTANCE OutpostLeaseSkew_TEExpression
    IN OutpostLeaseSkew_TEExpression!expression
----

_trace ==
    LET OutpostLeaseSkew_TETrace == INSTANCE OutpostLeaseSkew_TETrace
    IN OutpostLeaseSkew_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        renewWallTime = (116)
        /\
        leaderA = (TRUE)
        /\
        leaderB = (TRUE)
        /\
        clockSkew = (16)
        /\
        leaseHolder = ("B")
    )
----

_init ==
    /\ leaderA = _TETrace[1].leaderA
    /\ leaderB = _TETrace[1].leaderB
    /\ renewWallTime = _TETrace[1].renewWallTime
    /\ leaseHolder = _TETrace[1].leaseHolder
    /\ clockSkew = _TETrace[1].clockSkew
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ leaderA  = _TETrace[i].leaderA
        /\ leaderA' = _TETrace[j].leaderA
        /\ leaderB  = _TETrace[i].leaderB
        /\ leaderB' = _TETrace[j].leaderB
        /\ renewWallTime  = _TETrace[i].renewWallTime
        /\ renewWallTime' = _TETrace[j].renewWallTime
        /\ leaseHolder  = _TETrace[i].leaseHolder
        /\ leaseHolder' = _TETrace[j].leaseHolder
        /\ clockSkew  = _TETrace[i].clockSkew
        /\ clockSkew' = _TETrace[j].clockSkew

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("OutpostLeaseSkew_TTrace_1796389999.json", _TETrace)

=============================================================================

 Note that you can extract this module `OutpostLeaseSkew_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `OutpostLeaseSkew_TEExpression.tla` file takes precedence 
  over the module `OutpostLeaseSkew_TEExpression` below).

---- MODULE OutpostLeaseSkew_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, OutpostLeaseSkew, Naturals, TLC

expression == 
    [
        \* To hide variables of the `OutpostLeaseSkew` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        leaderA |-> leaderA
        ,leaderB |-> leaderB
        ,renewWallTime |-> renewWallTime
        ,leaseHolder |-> leaseHolder
        ,clockSkew |-> clockSkew
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_leaderAUnchanged |-> leaderA = leaderA'
        
        \* Format the `leaderA` variable as Json value.
        \* ,_leaderAJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(leaderA)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_leaderAModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].leaderA # _TETrace[s-1].leaderA
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE OutpostLeaseSkew_TETrace ----
\*EXTENDS IOUtils, OutpostLeaseSkew, TLC
\*
\*trace == IODeserialize("OutpostLeaseSkew_TTrace_1796389999.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE OutpostLeaseSkew_TETrace ----
EXTENDS OutpostLeaseSkew, TLC

trace == 
    <<
    ([renewWallTime |-> 100,leaderA |-> TRUE,leaderB |-> FALSE,clockSkew |-> 0,leaseHolder |-> "A"]),
    ([renewWallTime |-> 100,leaderA |-> TRUE,leaderB |-> FALSE,clockSkew |-> 16,leaseHolder |-> "A"]),
    ([renewWallTime |-> 116,leaderA |-> TRUE,leaderB |-> TRUE,clockSkew |-> 16,leaseHolder |-> "B"])
    >>
----


=============================================================================

---- CONFIG OutpostLeaseSkew_TTrace_1796389999 ----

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
\* Generated on Fri Dec 04 18:43:22 IST 2026