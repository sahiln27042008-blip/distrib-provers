---- MODULE NodeLifecycle_TTrace_1796041584 ----
EXTENDS Sequences, TLCExt, Toolbox, NodeLifecycle, Naturals, TLC

_expression ==
    LET NodeLifecycle_TEExpression == INSTANCE NodeLifecycle_TEExpression
    IN NodeLifecycle_TEExpression!expression
----

_trace ==
    LET NodeLifecycle_TETrace == INSTANCE NodeLifecycle_TETrace
    IN NodeLifecycle_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        tainterInFlight = ("idle")
        /\
        nodeTainted = (TRUE)
        /\
        taintQueued = (FALSE)
        /\
        allNodesUnhealthy = (TRUE)
        /\
        limiterRate = (0)
        /\
        disruptionMode = ("full_disruption")
    )
----

_init ==
    /\ nodeTainted = _TETrace[1].nodeTainted
    /\ limiterRate = _TETrace[1].limiterRate
    /\ allNodesUnhealthy = _TETrace[1].allNodesUnhealthy
    /\ taintQueued = _TETrace[1].taintQueued
    /\ tainterInFlight = _TETrace[1].tainterInFlight
    /\ disruptionMode = _TETrace[1].disruptionMode
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ nodeTainted  = _TETrace[i].nodeTainted
        /\ nodeTainted' = _TETrace[j].nodeTainted
        /\ limiterRate  = _TETrace[i].limiterRate
        /\ limiterRate' = _TETrace[j].limiterRate
        /\ allNodesUnhealthy  = _TETrace[i].allNodesUnhealthy
        /\ allNodesUnhealthy' = _TETrace[j].allNodesUnhealthy
        /\ taintQueued  = _TETrace[i].taintQueued
        /\ taintQueued' = _TETrace[j].taintQueued
        /\ tainterInFlight  = _TETrace[i].tainterInFlight
        /\ tainterInFlight' = _TETrace[j].tainterInFlight
        /\ disruptionMode  = _TETrace[i].disruptionMode
        /\ disruptionMode' = _TETrace[j].disruptionMode

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("NodeLifecycle_TTrace_1796041584.json", _TETrace)

=============================================================================

 Note that you can extract this module `NodeLifecycle_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `NodeLifecycle_TEExpression.tla` file takes precedence 
  over the module `NodeLifecycle_TEExpression` below).

---- MODULE NodeLifecycle_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, NodeLifecycle, Naturals, TLC

expression == 
    [
        \* To hide variables of the `NodeLifecycle` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        nodeTainted |-> nodeTainted
        ,limiterRate |-> limiterRate
        ,allNodesUnhealthy |-> allNodesUnhealthy
        ,taintQueued |-> taintQueued
        ,tainterInFlight |-> tainterInFlight
        ,disruptionMode |-> disruptionMode
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_nodeTaintedUnchanged |-> nodeTainted = nodeTainted'
        
        \* Format the `nodeTainted` variable as Json value.
        \* ,_nodeTaintedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(nodeTainted)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_nodeTaintedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].nodeTainted # _TETrace[s-1].nodeTainted
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE NodeLifecycle_TETrace ----
\*EXTENDS IOUtils, NodeLifecycle, TLC
\*
\*trace == IODeserialize("NodeLifecycle_TTrace_1796041584.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE NodeLifecycle_TETrace ----
EXTENDS NodeLifecycle, TLC

trace == 
    <<
    ([tainterInFlight |-> "idle",nodeTainted |-> FALSE,taintQueued |-> FALSE,allNodesUnhealthy |-> TRUE,limiterRate |-> 1,disruptionMode |-> "normal"]),
    ([tainterInFlight |-> "idle",nodeTainted |-> FALSE,taintQueued |-> TRUE,allNodesUnhealthy |-> TRUE,limiterRate |-> 1,disruptionMode |-> "normal"]),
    ([tainterInFlight |-> "has_popped",nodeTainted |-> FALSE,taintQueued |-> FALSE,allNodesUnhealthy |-> TRUE,limiterRate |-> 1,disruptionMode |-> "normal"]),
    ([tainterInFlight |-> "has_popped",nodeTainted |-> FALSE,taintQueued |-> FALSE,allNodesUnhealthy |-> TRUE,limiterRate |-> 0,disruptionMode |-> "full_disruption"]),
    ([tainterInFlight |-> "idle",nodeTainted |-> TRUE,taintQueued |-> FALSE,allNodesUnhealthy |-> TRUE,limiterRate |-> 0,disruptionMode |-> "full_disruption"])
    >>
----


=============================================================================

---- CONFIG NodeLifecycle_TTrace_1796041584 ----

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
\* Generated on Mon Nov 30 17:56:25 IST 2026