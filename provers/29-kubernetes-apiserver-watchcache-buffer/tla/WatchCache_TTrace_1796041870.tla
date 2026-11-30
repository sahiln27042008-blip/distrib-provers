---- MODULE WatchCache_TTrace_1796041870 ----
EXTENDS Sequences, TLCExt, Toolbox, WatchCache, Naturals, TLC

_expression ==
    LET WatchCache_TEExpression == INSTANCE WatchCache_TEExpression
    IN WatchCache_TEExpression!expression
----

_trace ==
    LET WatchCache_TETrace == INSTANCE WatchCache_TETrace
    IN WatchCache_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        headRV = (3)
        /\
        relistCount = (1)
        /\
        missedEvents = (TRUE)
        /\
        watcherRV = (3)
        /\
        oldestRV = (2)
    )
----

_init ==
    /\ missedEvents = _TETrace[1].missedEvents
    /\ headRV = _TETrace[1].headRV
    /\ relistCount = _TETrace[1].relistCount
    /\ oldestRV = _TETrace[1].oldestRV
    /\ watcherRV = _TETrace[1].watcherRV
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ missedEvents  = _TETrace[i].missedEvents
        /\ missedEvents' = _TETrace[j].missedEvents
        /\ headRV  = _TETrace[i].headRV
        /\ headRV' = _TETrace[j].headRV
        /\ relistCount  = _TETrace[i].relistCount
        /\ relistCount' = _TETrace[j].relistCount
        /\ oldestRV  = _TETrace[i].oldestRV
        /\ oldestRV' = _TETrace[j].oldestRV
        /\ watcherRV  = _TETrace[i].watcherRV
        /\ watcherRV' = _TETrace[j].watcherRV

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("WatchCache_TTrace_1796041870.json", _TETrace)

=============================================================================

 Note that you can extract this module `WatchCache_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `WatchCache_TEExpression.tla` file takes precedence 
  over the module `WatchCache_TEExpression` below).

---- MODULE WatchCache_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, WatchCache, Naturals, TLC

expression == 
    [
        \* To hide variables of the `WatchCache` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        missedEvents |-> missedEvents
        ,headRV |-> headRV
        ,relistCount |-> relistCount
        ,oldestRV |-> oldestRV
        ,watcherRV |-> watcherRV
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_missedEventsUnchanged |-> missedEvents = missedEvents'
        
        \* Format the `missedEvents` variable as Json value.
        \* ,_missedEventsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(missedEvents)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_missedEventsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].missedEvents # _TETrace[s-1].missedEvents
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE WatchCache_TETrace ----
\*EXTENDS IOUtils, WatchCache, TLC
\*
\*trace == IODeserialize("WatchCache_TTrace_1796041870.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE WatchCache_TETrace ----
EXTENDS WatchCache, TLC

trace == 
    <<
    ([headRV |-> 1,relistCount |-> 0,missedEvents |-> FALSE,watcherRV |-> 1,oldestRV |-> 1]),
    ([headRV |-> 2,relistCount |-> 0,missedEvents |-> FALSE,watcherRV |-> 1,oldestRV |-> 1]),
    ([headRV |-> 3,relistCount |-> 0,missedEvents |-> FALSE,watcherRV |-> 1,oldestRV |-> 2]),
    ([headRV |-> 3,relistCount |-> 1,missedEvents |-> TRUE,watcherRV |-> 3,oldestRV |-> 2])
    >>
----


=============================================================================

---- CONFIG WatchCache_TTrace_1796041870 ----
CONSTANTS
    BufferCap = 2
    MaxRV = 5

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
\* Generated on Mon Nov 30 18:01:10 IST 2026