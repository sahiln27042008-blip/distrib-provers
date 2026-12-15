---- MODULE HatchetRestHang_TTrace_1797335940 ----
EXTENDS Sequences, TLCExt, Toolbox, HatchetRestHang, Naturals, TLC

_expression ==
    LET HatchetRestHang_TEExpression == INSTANCE HatchetRestHang_TEExpression
    IN HatchetRestHang_TEExpression!expression
----

_trace ==
    LET HatchetRestHang_TETrace == INSTANCE HatchetRestHang_TETrace
    IN HatchetRestHang_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        packetDropped = (TRUE)
        /\
        state = ("WAITING")
    )
----

_init ==
    /\ state = _TETrace[1].state
    /\ packetDropped = _TETrace[1].packetDropped
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ packetDropped  = _TETrace[i].packetDropped
        /\ packetDropped' = _TETrace[j].packetDropped

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("HatchetRestHang_TTrace_1797335940.json", _TETrace)

=============================================================================

 Note that you can extract this module `HatchetRestHang_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `HatchetRestHang_TEExpression.tla` file takes precedence 
  over the module `HatchetRestHang_TEExpression` below).

---- MODULE HatchetRestHang_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, HatchetRestHang, Naturals, TLC

expression == 
    [
        \* To hide variables of the `HatchetRestHang` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        state |-> state
        ,packetDropped |-> packetDropped
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_stateUnchanged |-> state = state'
        
        \* Format the `state` variable as Json value.
        \* ,_stateJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(state)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_stateModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].state # _TETrace[s-1].state
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE HatchetRestHang_TETrace ----
\*EXTENDS IOUtils, HatchetRestHang, TLC
\*
\*trace == IODeserialize("HatchetRestHang_TTrace_1797335940.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE HatchetRestHang_TETrace ----
EXTENDS HatchetRestHang, TLC

trace == 
    <<
    ([packetDropped |-> FALSE,state |-> "IDLE"]),
    ([packetDropped |-> TRUE,state |-> "WAITING"])
    >>
----


=============================================================================

---- CONFIG HatchetRestHang_TTrace_1797335940 ----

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
\* Generated on Tue Dec 15 17:29:03 IST 2026