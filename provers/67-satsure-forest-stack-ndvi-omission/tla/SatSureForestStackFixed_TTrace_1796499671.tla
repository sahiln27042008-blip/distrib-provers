---- MODULE SatSureForestStackFixed_TTrace_1796499671 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, SatSureForestStackFixed

_expression ==
    LET SatSureForestStackFixed_TEExpression == INSTANCE SatSureForestStackFixed_TEExpression
    IN SatSureForestStackFixed_TEExpression!expression
----

_trace ==
    LET SatSureForestStackFixed_TETrace == INSTANCE SatSureForestStackFixed_TETrace
    IN SatSureForestStackFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        retries = (2)
        /\
        bandMissing = (FALSE)
        /\
        zeroByteCommitted = (FALSE)
    )
----

_init ==
    /\ zeroByteCommitted = _TETrace[1].zeroByteCommitted
    /\ bandMissing = _TETrace[1].bandMissing
    /\ retries = _TETrace[1].retries
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ zeroByteCommitted  = _TETrace[i].zeroByteCommitted
        /\ zeroByteCommitted' = _TETrace[j].zeroByteCommitted
        /\ bandMissing  = _TETrace[i].bandMissing
        /\ bandMissing' = _TETrace[j].bandMissing
        /\ retries  = _TETrace[i].retries
        /\ retries' = _TETrace[j].retries

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SatSureForestStackFixed_TTrace_1796499671.json", _TETrace)

=============================================================================

 Note that you can extract this module `SatSureForestStackFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SatSureForestStackFixed_TEExpression.tla` file takes precedence 
  over the module `SatSureForestStackFixed_TEExpression` below).

---- MODULE SatSureForestStackFixed_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, SatSureForestStackFixed

expression == 
    [
        \* To hide variables of the `SatSureForestStackFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        zeroByteCommitted |-> zeroByteCommitted
        ,bandMissing |-> bandMissing
        ,retries |-> retries
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_zeroByteCommittedUnchanged |-> zeroByteCommitted = zeroByteCommitted'
        
        \* Format the `zeroByteCommitted` variable as Json value.
        \* ,_zeroByteCommittedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(zeroByteCommitted)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_zeroByteCommittedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].zeroByteCommitted # _TETrace[s-1].zeroByteCommitted
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE SatSureForestStackFixed_TETrace ----
\*EXTENDS IOUtils, TLC, SatSureForestStackFixed
\*
\*trace == IODeserialize("SatSureForestStackFixed_TTrace_1796499671.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SatSureForestStackFixed_TETrace ----
EXTENDS TLC, SatSureForestStackFixed

trace == 
    <<
    ([retries |-> 0,bandMissing |-> FALSE,zeroByteCommitted |-> FALSE]),
    ([retries |-> 1,bandMissing |-> FALSE,zeroByteCommitted |-> FALSE]),
    ([retries |-> 2,bandMissing |-> FALSE,zeroByteCommitted |-> FALSE])
    >>
----


=============================================================================

---- CONFIG SatSureForestStackFixed_TTrace_1796499671 ----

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
\* Generated on Sun Dec 06 01:11:13 IST 2026