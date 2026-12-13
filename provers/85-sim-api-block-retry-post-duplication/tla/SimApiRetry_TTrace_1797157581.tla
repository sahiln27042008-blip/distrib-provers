---- MODULE SimApiRetry_TTrace_1797157581 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, SimApiRetry

_expression ==
    LET SimApiRetry_TEExpression == INSTANCE SimApiRetry_TEExpression
    IN SimApiRetry_TEExpression!expression
----

_trace ==
    LET SimApiRetry_TETrace == INSTANCE SimApiRetry_TETrace
    IN SimApiRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        responseLost = (TRUE)
        /\
        writes = (2)
        /\
        attempts = (2)
    )
----

_init ==
    /\ responseLost = _TETrace[1].responseLost
    /\ attempts = _TETrace[1].attempts
    /\ writes = _TETrace[1].writes
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ responseLost  = _TETrace[i].responseLost
        /\ responseLost' = _TETrace[j].responseLost
        /\ attempts  = _TETrace[i].attempts
        /\ attempts' = _TETrace[j].attempts
        /\ writes  = _TETrace[i].writes
        /\ writes' = _TETrace[j].writes

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SimApiRetry_TTrace_1797157581.json", _TETrace)

=============================================================================

 Note that you can extract this module `SimApiRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SimApiRetry_TEExpression.tla` file takes precedence 
  over the module `SimApiRetry_TEExpression` below).

---- MODULE SimApiRetry_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, SimApiRetry

expression == 
    [
        \* To hide variables of the `SimApiRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        responseLost |-> responseLost
        ,attempts |-> attempts
        ,writes |-> writes
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_responseLostUnchanged |-> responseLost = responseLost'
        
        \* Format the `responseLost` variable as Json value.
        \* ,_responseLostJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(responseLost)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_responseLostModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].responseLost # _TETrace[s-1].responseLost
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE SimApiRetry_TETrace ----
\*EXTENDS IOUtils, TLC, SimApiRetry
\*
\*trace == IODeserialize("SimApiRetry_TTrace_1797157581.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SimApiRetry_TETrace ----
EXTENDS TLC, SimApiRetry

trace == 
    <<
    ([responseLost |-> FALSE,writes |-> 0,attempts |-> 0]),
    ([responseLost |-> TRUE,writes |-> 1,attempts |-> 1]),
    ([responseLost |-> TRUE,writes |-> 2,attempts |-> 2])
    >>
----


=============================================================================

---- CONFIG SimApiRetry_TTrace_1797157581 ----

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
\* Generated on Sun Dec 13 15:56:22 IST 2026