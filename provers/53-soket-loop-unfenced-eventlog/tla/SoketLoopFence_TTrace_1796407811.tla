---- MODULE SoketLoopFence_TTrace_1796407811 ----
EXTENDS Sequences, TLCExt, SoketLoopFence, Toolbox, Naturals, TLC

_expression ==
    LET SoketLoopFence_TEExpression == INSTANCE SoketLoopFence_TEExpression
    IN SoketLoopFence_TEExpression!expression
----

_trace ==
    LET SoketLoopFence_TETrace == INSTANCE SoketLoopFence_TETrace
    IN SoketLoopFence_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        writerB = (TRUE)
        /\
        writerA = (TRUE)
        /\
        logLen = (2)
    )
----

_init ==
    /\ writerA = _TETrace[1].writerA
    /\ writerB = _TETrace[1].writerB
    /\ logLen = _TETrace[1].logLen
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ writerA  = _TETrace[i].writerA
        /\ writerA' = _TETrace[j].writerA
        /\ writerB  = _TETrace[i].writerB
        /\ writerB' = _TETrace[j].writerB
        /\ logLen  = _TETrace[i].logLen
        /\ logLen' = _TETrace[j].logLen

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SoketLoopFence_TTrace_1796407811.json", _TETrace)

=============================================================================

 Note that you can extract this module `SoketLoopFence_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SoketLoopFence_TEExpression.tla` file takes precedence 
  over the module `SoketLoopFence_TEExpression` below).

---- MODULE SoketLoopFence_TEExpression ----
EXTENDS Sequences, TLCExt, SoketLoopFence, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `SoketLoopFence` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        writerA |-> writerA
        ,writerB |-> writerB
        ,logLen |-> logLen
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_writerAUnchanged |-> writerA = writerA'
        
        \* Format the `writerA` variable as Json value.
        \* ,_writerAJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(writerA)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_writerAModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].writerA # _TETrace[s-1].writerA
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE SoketLoopFence_TETrace ----
\*EXTENDS IOUtils, SoketLoopFence, TLC
\*
\*trace == IODeserialize("SoketLoopFence_TTrace_1796407811.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SoketLoopFence_TETrace ----
EXTENDS SoketLoopFence, TLC

trace == 
    <<
    ([writerB |-> TRUE,writerA |-> TRUE,logLen |-> 0]),
    ([writerB |-> TRUE,writerA |-> TRUE,logLen |-> 2])
    >>
----


=============================================================================

---- CONFIG SoketLoopFence_TTrace_1796407811 ----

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
\* Generated on Fri Dec 04 23:40:12 IST 2026