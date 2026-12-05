---- MODULE AeonPipeopsMcp_TTrace_1796490392 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, AeonPipeopsMcp

_expression ==
    LET AeonPipeopsMcp_TEExpression == INSTANCE AeonPipeopsMcp_TEExpression
    IN AeonPipeopsMcp_TEExpression!expression
----

_trace ==
    LET AeonPipeopsMcp_TETrace == INSTANCE AeonPipeopsMcp_TETrace
    IN AeonPipeopsMcp_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        brokenRetries = (3)
        /\
        deploys = (2)
    )
----

_init ==
    /\ deploys = _TETrace[1].deploys
    /\ brokenRetries = _TETrace[1].brokenRetries
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ deploys  = _TETrace[i].deploys
        /\ deploys' = _TETrace[j].deploys
        /\ brokenRetries  = _TETrace[i].brokenRetries
        /\ brokenRetries' = _TETrace[j].brokenRetries

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AeonPipeopsMcp_TTrace_1796490392.json", _TETrace)

=============================================================================

 Note that you can extract this module `AeonPipeopsMcp_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AeonPipeopsMcp_TEExpression.tla` file takes precedence 
  over the module `AeonPipeopsMcp_TEExpression` below).

---- MODULE AeonPipeopsMcp_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, AeonPipeopsMcp

expression == 
    [
        \* To hide variables of the `AeonPipeopsMcp` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        deploys |-> deploys
        ,brokenRetries |-> brokenRetries
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_deploysUnchanged |-> deploys = deploys'
        
        \* Format the `deploys` variable as Json value.
        \* ,_deploysJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(deploys)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_deploysModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].deploys # _TETrace[s-1].deploys
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AeonPipeopsMcp_TETrace ----
\*EXTENDS IOUtils, TLC, AeonPipeopsMcp
\*
\*trace == IODeserialize("AeonPipeopsMcp_TTrace_1796490392.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AeonPipeopsMcp_TETrace ----
EXTENDS TLC, AeonPipeopsMcp

trace == 
    <<
    ([brokenRetries |-> 0,deploys |-> 0]),
    ([brokenRetries |-> 3,deploys |-> 2])
    >>
----


=============================================================================

---- CONFIG AeonPipeopsMcp_TTrace_1796490392 ----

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
\* Generated on Sat Dec 05 22:36:34 IST 2026