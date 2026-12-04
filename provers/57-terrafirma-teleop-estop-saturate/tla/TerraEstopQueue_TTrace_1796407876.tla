---- MODULE TerraEstopQueue_TTrace_1796407876 ----
EXTENDS TerraEstopQueue, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET TerraEstopQueue_TEExpression == INSTANCE TerraEstopQueue_TEExpression
    IN TerraEstopQueue_TEExpression!expression
----

_trace ==
    LET TerraEstopQueue_TETrace == INSTANCE TerraEstopQueue_TETrace
    IN TerraEstopQueue_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        estopSent = (TRUE)
        /\
        estopDelivered = (FALSE)
        /\
        lidarQueued = (10)
    )
----

_init ==
    /\ lidarQueued = _TETrace[1].lidarQueued
    /\ estopDelivered = _TETrace[1].estopDelivered
    /\ estopSent = _TETrace[1].estopSent
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ lidarQueued  = _TETrace[i].lidarQueued
        /\ lidarQueued' = _TETrace[j].lidarQueued
        /\ estopDelivered  = _TETrace[i].estopDelivered
        /\ estopDelivered' = _TETrace[j].estopDelivered
        /\ estopSent  = _TETrace[i].estopSent
        /\ estopSent' = _TETrace[j].estopSent

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("TerraEstopQueue_TTrace_1796407876.json", _TETrace)

=============================================================================

 Note that you can extract this module `TerraEstopQueue_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `TerraEstopQueue_TEExpression.tla` file takes precedence 
  over the module `TerraEstopQueue_TEExpression` below).

---- MODULE TerraEstopQueue_TEExpression ----
EXTENDS TerraEstopQueue, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `TerraEstopQueue` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        lidarQueued |-> lidarQueued
        ,estopDelivered |-> estopDelivered
        ,estopSent |-> estopSent
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lidarQueuedUnchanged |-> lidarQueued = lidarQueued'
        
        \* Format the `lidarQueued` variable as Json value.
        \* ,_lidarQueuedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(lidarQueued)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lidarQueuedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].lidarQueued # _TETrace[s-1].lidarQueued
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE TerraEstopQueue_TETrace ----
\*EXTENDS TerraEstopQueue, IOUtils, TLC
\*
\*trace == IODeserialize("TerraEstopQueue_TTrace_1796407876.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE TerraEstopQueue_TETrace ----
EXTENDS TerraEstopQueue, TLC

trace == 
    <<
    ([estopSent |-> FALSE,estopDelivered |-> FALSE,lidarQueued |-> 10]),
    ([estopSent |-> TRUE,estopDelivered |-> FALSE,lidarQueued |-> 10])
    >>
----


=============================================================================

---- CONFIG TerraEstopQueue_TTrace_1796407876 ----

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
\* Generated on Fri Dec 04 23:41:17 IST 2026