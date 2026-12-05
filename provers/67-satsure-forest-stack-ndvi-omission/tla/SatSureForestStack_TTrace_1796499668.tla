---- MODULE SatSureForestStack_TTrace_1796499668 ----
EXTENDS Sequences, TLCExt, Toolbox, SatSureForestStack, Naturals, TLC

_expression ==
    LET SatSureForestStack_TEExpression == INSTANCE SatSureForestStack_TEExpression
    IN SatSureForestStack_TEExpression!expression
----

_trace ==
    LET SatSureForestStack_TETrace == INSTANCE SatSureForestStack_TETrace
    IN SatSureForestStack_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        bandMissing = (TRUE)
        /\
        zeroByteCommitted = (FALSE)
    )
----

_init ==
    /\ zeroByteCommitted = _TETrace[1].zeroByteCommitted
    /\ bandMissing = _TETrace[1].bandMissing
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ zeroByteCommitted  = _TETrace[i].zeroByteCommitted
        /\ zeroByteCommitted' = _TETrace[j].zeroByteCommitted
        /\ bandMissing  = _TETrace[i].bandMissing
        /\ bandMissing' = _TETrace[j].bandMissing

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SatSureForestStack_TTrace_1796499668.json", _TETrace)

=============================================================================

 Note that you can extract this module `SatSureForestStack_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SatSureForestStack_TEExpression.tla` file takes precedence 
  over the module `SatSureForestStack_TEExpression` below).

---- MODULE SatSureForestStack_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, SatSureForestStack, Naturals, TLC

expression == 
    [
        \* To hide variables of the `SatSureForestStack` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        zeroByteCommitted |-> zeroByteCommitted
        ,bandMissing |-> bandMissing
        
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
\*---- MODULE SatSureForestStack_TETrace ----
\*EXTENDS IOUtils, SatSureForestStack, TLC
\*
\*trace == IODeserialize("SatSureForestStack_TTrace_1796499668.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SatSureForestStack_TETrace ----
EXTENDS SatSureForestStack, TLC

trace == 
    <<
    ([bandMissing |-> FALSE,zeroByteCommitted |-> FALSE]),
    ([bandMissing |-> TRUE,zeroByteCommitted |-> FALSE])
    >>
----


=============================================================================

---- CONFIG SatSureForestStack_TTrace_1796499668 ----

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
\* Generated on Sun Dec 06 01:11:11 IST 2026