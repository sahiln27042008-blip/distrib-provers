---- MODULE AmadeusCallBridge_TTrace_1796986887 ----
EXTENDS Sequences, TLCExt, AmadeusCallBridge, Toolbox, Naturals, TLC

_expression ==
    LET AmadeusCallBridge_TEExpression == INSTANCE AmadeusCallBridge_TEExpression
    IN AmadeusCallBridge_TEExpression!expression
----

_trace ==
    LET AmadeusCallBridge_TETrace == INSTANCE AmadeusCallBridge_TETrace
    IN AmadeusCallBridge_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        rpcError = ("none")
        /\
        receiptSuccess = ("none")
        /\
        txFinalized = (FALSE)
        /\
        orderQueued = (FALSE)
    )
----

_init ==
    /\ orderQueued = _TETrace[1].orderQueued
    /\ rpcError = _TETrace[1].rpcError
    /\ receiptSuccess = _TETrace[1].receiptSuccess
    /\ txFinalized = _TETrace[1].txFinalized
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ orderQueued  = _TETrace[i].orderQueued
        /\ orderQueued' = _TETrace[j].orderQueued
        /\ rpcError  = _TETrace[i].rpcError
        /\ rpcError' = _TETrace[j].rpcError
        /\ receiptSuccess  = _TETrace[i].receiptSuccess
        /\ receiptSuccess' = _TETrace[j].receiptSuccess
        /\ txFinalized  = _TETrace[i].txFinalized
        /\ txFinalized' = _TETrace[j].txFinalized

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AmadeusCallBridge_TTrace_1796986887.json", _TETrace)

=============================================================================

 Note that you can extract this module `AmadeusCallBridge_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AmadeusCallBridge_TEExpression.tla` file takes precedence 
  over the module `AmadeusCallBridge_TEExpression` below).

---- MODULE AmadeusCallBridge_TEExpression ----
EXTENDS Sequences, TLCExt, AmadeusCallBridge, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AmadeusCallBridge` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        orderQueued |-> orderQueued
        ,rpcError |-> rpcError
        ,receiptSuccess |-> receiptSuccess
        ,txFinalized |-> txFinalized
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_orderQueuedUnchanged |-> orderQueued = orderQueued'
        
        \* Format the `orderQueued` variable as Json value.
        \* ,_orderQueuedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(orderQueued)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_orderQueuedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].orderQueued # _TETrace[s-1].orderQueued
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AmadeusCallBridge_TETrace ----
\*EXTENDS IOUtils, AmadeusCallBridge, TLC
\*
\*trace == IODeserialize("AmadeusCallBridge_TTrace_1796986887.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AmadeusCallBridge_TETrace ----
EXTENDS AmadeusCallBridge, TLC

trace == 
    <<
    ([rpcError |-> "none",receiptSuccess |-> "none",txFinalized |-> FALSE,orderQueued |-> TRUE]),
    ([rpcError |-> "timeout",receiptSuccess |-> "none",txFinalized |-> FALSE,orderQueued |-> TRUE]),
    ([rpcError |-> "none",receiptSuccess |-> "none",txFinalized |-> FALSE,orderQueued |-> FALSE])
    >>
----


=============================================================================

---- CONFIG AmadeusCallBridge_TTrace_1796986887 ----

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
\* Generated on Fri Dec 11 16:31:28 IST 2026