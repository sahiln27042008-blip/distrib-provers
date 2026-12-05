---- MODULE BasetenSwitchDoor_TTrace_1796478395 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, BasetenSwitchDoor

_expression ==
    LET BasetenSwitchDoor_TEExpression == INSTANCE BasetenSwitchDoor_TEExpression
    IN BasetenSwitchDoor_TEExpression!expression
----

_trace ==
    LET BasetenSwitchDoor_TETrace == INSTANCE BasetenSwitchDoor_TETrace
    IN BasetenSwitchDoor_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        routerCommits = (1)
        /\
        fallbackCommits = (1)
    )
----

_init ==
    /\ routerCommits = _TETrace[1].routerCommits
    /\ fallbackCommits = _TETrace[1].fallbackCommits
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ routerCommits  = _TETrace[i].routerCommits
        /\ routerCommits' = _TETrace[j].routerCommits
        /\ fallbackCommits  = _TETrace[i].fallbackCommits
        /\ fallbackCommits' = _TETrace[j].fallbackCommits

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("BasetenSwitchDoor_TTrace_1796478395.json", _TETrace)

=============================================================================

 Note that you can extract this module `BasetenSwitchDoor_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `BasetenSwitchDoor_TEExpression.tla` file takes precedence 
  over the module `BasetenSwitchDoor_TEExpression` below).

---- MODULE BasetenSwitchDoor_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, BasetenSwitchDoor

expression == 
    [
        \* To hide variables of the `BasetenSwitchDoor` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        routerCommits |-> routerCommits
        ,fallbackCommits |-> fallbackCommits
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_routerCommitsUnchanged |-> routerCommits = routerCommits'
        
        \* Format the `routerCommits` variable as Json value.
        \* ,_routerCommitsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(routerCommits)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_routerCommitsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].routerCommits # _TETrace[s-1].routerCommits
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE BasetenSwitchDoor_TETrace ----
\*EXTENDS IOUtils, TLC, BasetenSwitchDoor
\*
\*trace == IODeserialize("BasetenSwitchDoor_TTrace_1796478395.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE BasetenSwitchDoor_TETrace ----
EXTENDS TLC, BasetenSwitchDoor

trace == 
    <<
    ([routerCommits |-> 0,fallbackCommits |-> 0]),
    ([routerCommits |-> 1,fallbackCommits |-> 1])
    >>
----


=============================================================================

---- CONFIG BasetenSwitchDoor_TTrace_1796478395 ----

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
\* Generated on Sat Dec 05 19:16:37 IST 2026