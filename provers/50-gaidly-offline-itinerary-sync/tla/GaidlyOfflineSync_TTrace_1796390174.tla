---- MODULE GaidlyOfflineSync_TTrace_1796390174 ----
EXTENDS Sequences, TLCExt, Toolbox, GaidlyOfflineSync, Naturals, TLC

_expression ==
    LET GaidlyOfflineSync_TEExpression == INSTANCE GaidlyOfflineSync_TEExpression
    IN GaidlyOfflineSync_TEExpression!expression
----

_trace ==
    LET GaidlyOfflineSync_TETrace == INSTANCE GaidlyOfflineSync_TETrace
    IN GaidlyOfflineSync_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        serverStops = (1)
        /\
        lostEdits = (1)
    )
----

_init ==
    /\ lostEdits = _TETrace[1].lostEdits
    /\ serverStops = _TETrace[1].serverStops
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ lostEdits  = _TETrace[i].lostEdits
        /\ lostEdits' = _TETrace[j].lostEdits
        /\ serverStops  = _TETrace[i].serverStops
        /\ serverStops' = _TETrace[j].serverStops

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("GaidlyOfflineSync_TTrace_1796390174.json", _TETrace)

=============================================================================

 Note that you can extract this module `GaidlyOfflineSync_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `GaidlyOfflineSync_TEExpression.tla` file takes precedence 
  over the module `GaidlyOfflineSync_TEExpression` below).

---- MODULE GaidlyOfflineSync_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, GaidlyOfflineSync, Naturals, TLC

expression == 
    [
        \* To hide variables of the `GaidlyOfflineSync` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        lostEdits |-> lostEdits
        ,serverStops |-> serverStops
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lostEditsUnchanged |-> lostEdits = lostEdits'
        
        \* Format the `lostEdits` variable as Json value.
        \* ,_lostEditsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(lostEdits)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lostEditsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].lostEdits # _TETrace[s-1].lostEdits
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE GaidlyOfflineSync_TETrace ----
\*EXTENDS IOUtils, GaidlyOfflineSync, TLC
\*
\*trace == IODeserialize("GaidlyOfflineSync_TTrace_1796390174.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE GaidlyOfflineSync_TETrace ----
EXTENDS GaidlyOfflineSync, TLC

trace == 
    <<
    ([serverStops |-> 2,lostEdits |-> 0]),
    ([serverStops |-> 1,lostEdits |-> 1])
    >>
----


=============================================================================

---- CONFIG GaidlyOfflineSync_TTrace_1796390174 ----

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
\* Generated on Fri Dec 04 18:46:15 IST 2026