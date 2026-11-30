---- MODULE StatusManager404_TTrace_1796039768 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, StatusManager404

_expression ==
    LET StatusManager404_TEExpression == INSTANCE StatusManager404_TEExpression
    IN StatusManager404_TEExpression!expression
----

_trace ==
    LET StatusManager404_TETrace == INSTANCE StatusManager404_TETrace
    IN StatusManager404_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        localVersion = (1)
        /\
        apiStatusVersion = (0)
        /\
        serverPodExists = (FALSE)
        /\
        getCalls404 = (2)
        /\
        hasLocalStatus = (TRUE)
    )
----

_init ==
    /\ localVersion = _TETrace[1].localVersion
    /\ apiStatusVersion = _TETrace[1].apiStatusVersion
    /\ serverPodExists = _TETrace[1].serverPodExists
    /\ hasLocalStatus = _TETrace[1].hasLocalStatus
    /\ getCalls404 = _TETrace[1].getCalls404
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ localVersion  = _TETrace[i].localVersion
        /\ localVersion' = _TETrace[j].localVersion
        /\ apiStatusVersion  = _TETrace[i].apiStatusVersion
        /\ apiStatusVersion' = _TETrace[j].apiStatusVersion
        /\ serverPodExists  = _TETrace[i].serverPodExists
        /\ serverPodExists' = _TETrace[j].serverPodExists
        /\ hasLocalStatus  = _TETrace[i].hasLocalStatus
        /\ hasLocalStatus' = _TETrace[j].hasLocalStatus
        /\ getCalls404  = _TETrace[i].getCalls404
        /\ getCalls404' = _TETrace[j].getCalls404

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("StatusManager404_TTrace_1796039768.json", _TETrace)

=============================================================================

 Note that you can extract this module `StatusManager404_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `StatusManager404_TEExpression.tla` file takes precedence 
  over the module `StatusManager404_TEExpression` below).

---- MODULE StatusManager404_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, StatusManager404

expression == 
    [
        \* To hide variables of the `StatusManager404` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        localVersion |-> localVersion
        ,apiStatusVersion |-> apiStatusVersion
        ,serverPodExists |-> serverPodExists
        ,hasLocalStatus |-> hasLocalStatus
        ,getCalls404 |-> getCalls404
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_localVersionUnchanged |-> localVersion = localVersion'
        
        \* Format the `localVersion` variable as Json value.
        \* ,_localVersionJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(localVersion)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_localVersionModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].localVersion # _TETrace[s-1].localVersion
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE StatusManager404_TETrace ----
\*EXTENDS IOUtils, TLC, StatusManager404
\*
\*trace == IODeserialize("StatusManager404_TTrace_1796039768.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE StatusManager404_TETrace ----
EXTENDS TLC, StatusManager404

trace == 
    <<
    ([localVersion |-> 1,apiStatusVersion |-> 0,serverPodExists |-> TRUE,getCalls404 |-> 0,hasLocalStatus |-> TRUE]),
    ([localVersion |-> 1,apiStatusVersion |-> 0,serverPodExists |-> FALSE,getCalls404 |-> 0,hasLocalStatus |-> TRUE]),
    ([localVersion |-> 1,apiStatusVersion |-> 0,serverPodExists |-> FALSE,getCalls404 |-> 1,hasLocalStatus |-> TRUE]),
    ([localVersion |-> 1,apiStatusVersion |-> 0,serverPodExists |-> FALSE,getCalls404 |-> 2,hasLocalStatus |-> TRUE])
    >>
----


=============================================================================

---- CONFIG StatusManager404_TTrace_1796039768 ----
CONSTANTS
    Max404Calls = 3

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
\* Generated on Mon Nov 30 17:26:09 IST 2026