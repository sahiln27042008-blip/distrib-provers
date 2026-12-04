---- MODULE NarrativeToctou_TTrace_1796407807 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, NarrativeToctou

_expression ==
    LET NarrativeToctou_TEExpression == INSTANCE NarrativeToctou_TEExpression
    IN NarrativeToctou_TEExpression!expression
----

_trace ==
    LET NarrativeToctou_TETrace == INSTANCE NarrativeToctou_TETrace
    IN NarrativeToctou_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        approved = (TRUE)
        /\
        reviewVer = (1)
        /\
        policyVer = (2)
    )
----

_init ==
    /\ approved = _TETrace[1].approved
    /\ policyVer = _TETrace[1].policyVer
    /\ reviewVer = _TETrace[1].reviewVer
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ approved  = _TETrace[i].approved
        /\ approved' = _TETrace[j].approved
        /\ policyVer  = _TETrace[i].policyVer
        /\ policyVer' = _TETrace[j].policyVer
        /\ reviewVer  = _TETrace[i].reviewVer
        /\ reviewVer' = _TETrace[j].reviewVer

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("NarrativeToctou_TTrace_1796407807.json", _TETrace)

=============================================================================

 Note that you can extract this module `NarrativeToctou_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `NarrativeToctou_TEExpression.tla` file takes precedence 
  over the module `NarrativeToctou_TEExpression` below).

---- MODULE NarrativeToctou_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, NarrativeToctou

expression == 
    [
        \* To hide variables of the `NarrativeToctou` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        approved |-> approved
        ,policyVer |-> policyVer
        ,reviewVer |-> reviewVer
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_approvedUnchanged |-> approved = approved'
        
        \* Format the `approved` variable as Json value.
        \* ,_approvedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(approved)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_approvedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].approved # _TETrace[s-1].approved
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE NarrativeToctou_TETrace ----
\*EXTENDS IOUtils, TLC, NarrativeToctou
\*
\*trace == IODeserialize("NarrativeToctou_TTrace_1796407807.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE NarrativeToctou_TETrace ----
EXTENDS TLC, NarrativeToctou

trace == 
    <<
    ([approved |-> FALSE,reviewVer |-> 1,policyVer |-> 1]),
    ([approved |-> FALSE,reviewVer |-> 1,policyVer |-> 2]),
    ([approved |-> TRUE,reviewVer |-> 1,policyVer |-> 2])
    >>
----


=============================================================================

---- CONFIG NarrativeToctou_TTrace_1796407807 ----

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
\* Generated on Fri Dec 04 23:40:08 IST 2026