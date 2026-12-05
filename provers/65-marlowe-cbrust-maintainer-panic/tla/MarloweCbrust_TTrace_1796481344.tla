---- MODULE MarloweCbrust_TTrace_1796481344 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MarloweCbrust

_expression ==
    LET MarloweCbrust_TEExpression == INSTANCE MarloweCbrust_TEExpression
    IN MarloweCbrust_TEExpression!expression
----

_trace ==
    LET MarloweCbrust_TETrace == INSTANCE MarloweCbrust_TETrace
    IN MarloweCbrust_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        maintainerAlive = (FALSE)
        /\
        activeWorkers = (0)
    )
----

_init ==
    /\ activeWorkers = _TETrace[1].activeWorkers
    /\ maintainerAlive = _TETrace[1].maintainerAlive
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ activeWorkers  = _TETrace[i].activeWorkers
        /\ activeWorkers' = _TETrace[j].activeWorkers
        /\ maintainerAlive  = _TETrace[i].maintainerAlive
        /\ maintainerAlive' = _TETrace[j].maintainerAlive

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MarloweCbrust_TTrace_1796481344.json", _TETrace)

=============================================================================

 Note that you can extract this module `MarloweCbrust_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MarloweCbrust_TEExpression.tla` file takes precedence 
  over the module `MarloweCbrust_TEExpression` below).

---- MODULE MarloweCbrust_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MarloweCbrust

expression == 
    [
        \* To hide variables of the `MarloweCbrust` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        activeWorkers |-> activeWorkers
        ,maintainerAlive |-> maintainerAlive
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_activeWorkersUnchanged |-> activeWorkers = activeWorkers'
        
        \* Format the `activeWorkers` variable as Json value.
        \* ,_activeWorkersJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(activeWorkers)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_activeWorkersModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].activeWorkers # _TETrace[s-1].activeWorkers
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE MarloweCbrust_TETrace ----
\*EXTENDS IOUtils, TLC, MarloweCbrust
\*
\*trace == IODeserialize("MarloweCbrust_TTrace_1796481344.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MarloweCbrust_TETrace ----
EXTENDS TLC, MarloweCbrust

trace == 
    <<
    ([maintainerAlive |-> TRUE,activeWorkers |-> 0]),
    ([maintainerAlive |-> FALSE,activeWorkers |-> 0])
    >>
----


=============================================================================

---- CONFIG MarloweCbrust_TTrace_1796481344 ----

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
\* Generated on Sat Dec 05 20:05:46 IST 2026