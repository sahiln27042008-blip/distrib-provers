---- MODULE OoakClickhouseMcp_TTrace_1796478386 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, OoakClickhouseMcp

_expression ==
    LET OoakClickhouseMcp_TEExpression == INSTANCE OoakClickhouseMcp_TEExpression
    IN OoakClickhouseMcp_TEExpression!expression
----

_trace ==
    LET OoakClickhouseMcp_TETrace == INSTANCE OoakClickhouseMcp_TETrace
    IN OoakClickhouseMcp_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        loopBlocked = (TRUE)
        /\
        listResourcesCrashed = (FALSE)
    )
----

_init ==
    /\ listResourcesCrashed = _TETrace[1].listResourcesCrashed
    /\ loopBlocked = _TETrace[1].loopBlocked
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ listResourcesCrashed  = _TETrace[i].listResourcesCrashed
        /\ listResourcesCrashed' = _TETrace[j].listResourcesCrashed
        /\ loopBlocked  = _TETrace[i].loopBlocked
        /\ loopBlocked' = _TETrace[j].loopBlocked

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("OoakClickhouseMcp_TTrace_1796478386.json", _TETrace)

=============================================================================

 Note that you can extract this module `OoakClickhouseMcp_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `OoakClickhouseMcp_TEExpression.tla` file takes precedence 
  over the module `OoakClickhouseMcp_TEExpression` below).

---- MODULE OoakClickhouseMcp_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, OoakClickhouseMcp

expression == 
    [
        \* To hide variables of the `OoakClickhouseMcp` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        listResourcesCrashed |-> listResourcesCrashed
        ,loopBlocked |-> loopBlocked
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_listResourcesCrashedUnchanged |-> listResourcesCrashed = listResourcesCrashed'
        
        \* Format the `listResourcesCrashed` variable as Json value.
        \* ,_listResourcesCrashedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(listResourcesCrashed)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_listResourcesCrashedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].listResourcesCrashed # _TETrace[s-1].listResourcesCrashed
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE OoakClickhouseMcp_TETrace ----
\*EXTENDS IOUtils, TLC, OoakClickhouseMcp
\*
\*trace == IODeserialize("OoakClickhouseMcp_TTrace_1796478386.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE OoakClickhouseMcp_TETrace ----
EXTENDS TLC, OoakClickhouseMcp

trace == 
    <<
    ([loopBlocked |-> FALSE,listResourcesCrashed |-> FALSE]),
    ([loopBlocked |-> TRUE,listResourcesCrashed |-> FALSE])
    >>
----


=============================================================================

---- CONFIG OoakClickhouseMcp_TTrace_1796478386 ----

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
\* Generated on Sat Dec 05 19:16:27 IST 2026