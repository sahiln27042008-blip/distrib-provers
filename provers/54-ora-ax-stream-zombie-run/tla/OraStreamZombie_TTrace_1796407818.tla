---- MODULE OraStreamZombie_TTrace_1796407818 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, OraStreamZombie

_expression ==
    LET OraStreamZombie_TEExpression == INSTANCE OraStreamZombie_TEExpression
    IN OraStreamZombie_TEExpression!expression
----

_trace ==
    LET OraStreamZombie_TETrace == INSTANCE OraStreamZombie_TETrace
    IN OraStreamZombie_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        streamDrops = (6)
        /\
        status = ("running")
    )
----

_init ==
    /\ streamDrops = _TETrace[1].streamDrops
    /\ status = _TETrace[1].status
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ streamDrops  = _TETrace[i].streamDrops
        /\ streamDrops' = _TETrace[j].streamDrops
        /\ status  = _TETrace[i].status
        /\ status' = _TETrace[j].status

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("OraStreamZombie_TTrace_1796407818.json", _TETrace)

=============================================================================

 Note that you can extract this module `OraStreamZombie_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `OraStreamZombie_TEExpression.tla` file takes precedence 
  over the module `OraStreamZombie_TEExpression` below).

---- MODULE OraStreamZombie_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, OraStreamZombie

expression == 
    [
        \* To hide variables of the `OraStreamZombie` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        streamDrops |-> streamDrops
        ,status |-> status
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_streamDropsUnchanged |-> streamDrops = streamDrops'
        
        \* Format the `streamDrops` variable as Json value.
        \* ,_streamDropsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(streamDrops)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_streamDropsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].streamDrops # _TETrace[s-1].streamDrops
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE OraStreamZombie_TETrace ----
\*EXTENDS IOUtils, TLC, OraStreamZombie
\*
\*trace == IODeserialize("OraStreamZombie_TTrace_1796407818.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE OraStreamZombie_TETrace ----
EXTENDS TLC, OraStreamZombie

trace == 
    <<
    ([streamDrops |-> 0,status |-> "running"]),
    ([streamDrops |-> 6,status |-> "running"])
    >>
----


=============================================================================

---- CONFIG OraStreamZombie_TTrace_1796407818 ----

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
\* Generated on Fri Dec 04 23:40:19 IST 2026