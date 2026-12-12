---- MODULE Hive82Fixed_TTrace_1797097480 ----
EXTENDS Sequences, TLCExt, Hive82Fixed, Toolbox, Naturals, TLC

_expression ==
    LET Hive82Fixed_TEExpression == INSTANCE Hive82Fixed_TEExpression
    IN Hive82Fixed_TEExpression!expression
----

_trace ==
    LET Hive82Fixed_TETrace == INSTANCE Hive82Fixed_TETrace
    IN Hive82Fixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        pc = ((2 :> 3 @@ 3 :> 0))
        /\
        held = ({2})
        /\
        lock = (2)
    )
----

_init ==
    /\ lock = _TETrace[1].lock
    /\ held = _TETrace[1].held
    /\ pc = _TETrace[1].pc
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ lock  = _TETrace[i].lock
        /\ lock' = _TETrace[j].lock
        /\ held  = _TETrace[i].held
        /\ held' = _TETrace[j].held
        /\ pc  = _TETrace[i].pc
        /\ pc' = _TETrace[j].pc

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("Hive82Fixed_TTrace_1797097480.json", _TETrace)

=============================================================================

 Note that you can extract this module `Hive82Fixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Hive82Fixed_TEExpression.tla` file takes precedence 
  over the module `Hive82Fixed_TEExpression` below).

---- MODULE Hive82Fixed_TEExpression ----
EXTENDS Sequences, TLCExt, Hive82Fixed, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `Hive82Fixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        lock |-> lock
        ,held |-> held
        ,pc |-> pc
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lockUnchanged |-> lock = lock'
        
        \* Format the `lock` variable as Json value.
        \* ,_lockJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(lock)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lockModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].lock # _TETrace[s-1].lock
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE Hive82Fixed_TETrace ----
\*EXTENDS IOUtils, Hive82Fixed, TLC
\*
\*trace == IODeserialize("Hive82Fixed_TTrace_1797097480.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Hive82Fixed_TETrace ----
EXTENDS Hive82Fixed, TLC

trace == 
    <<
    ([pc |-> (2 :> 0 @@ 3 :> 0),held |-> {},lock |-> 1]),
    ([pc |-> (2 :> 1 @@ 3 :> 0),held |-> {},lock |-> 1]),
    ([pc |-> (2 :> 2 @@ 3 :> 0),held |-> {},lock |-> 0]),
    ([pc |-> (2 :> 3 @@ 3 :> 0),held |-> {2},lock |-> 2])
    >>
----


=============================================================================

---- CONFIG Hive82Fixed_TTrace_1797097480 ----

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
\* Generated on Sat Dec 12 23:14:42 IST 2026