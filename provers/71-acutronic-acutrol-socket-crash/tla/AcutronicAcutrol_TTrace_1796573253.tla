---- MODULE AcutronicAcutrol_TTrace_1796573253 ----
EXTENDS AcutronicAcutrol, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET AcutronicAcutrol_TEExpression == INSTANCE AcutronicAcutrol_TEExpression
    IN AcutronicAcutrol_TEExpression!expression
----

_trace ==
    LET AcutronicAcutrol_TETrace == INSTANCE AcutronicAcutrol_TETrace
    IN AcutronicAcutrol_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        lockDeadlocked = (TRUE)
        /\
        crashedOnEmptyRecv = (FALSE)
    )
----

_init ==
    /\ lockDeadlocked = _TETrace[1].lockDeadlocked
    /\ crashedOnEmptyRecv = _TETrace[1].crashedOnEmptyRecv
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ lockDeadlocked  = _TETrace[i].lockDeadlocked
        /\ lockDeadlocked' = _TETrace[j].lockDeadlocked
        /\ crashedOnEmptyRecv  = _TETrace[i].crashedOnEmptyRecv
        /\ crashedOnEmptyRecv' = _TETrace[j].crashedOnEmptyRecv

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AcutronicAcutrol_TTrace_1796573253.json", _TETrace)

=============================================================================

 Note that you can extract this module `AcutronicAcutrol_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AcutronicAcutrol_TEExpression.tla` file takes precedence 
  over the module `AcutronicAcutrol_TEExpression` below).

---- MODULE AcutronicAcutrol_TEExpression ----
EXTENDS AcutronicAcutrol, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AcutronicAcutrol` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        lockDeadlocked |-> lockDeadlocked
        ,crashedOnEmptyRecv |-> crashedOnEmptyRecv
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lockDeadlockedUnchanged |-> lockDeadlocked = lockDeadlocked'
        
        \* Format the `lockDeadlocked` variable as Json value.
        \* ,_lockDeadlockedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(lockDeadlocked)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lockDeadlockedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].lockDeadlocked # _TETrace[s-1].lockDeadlocked
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AcutronicAcutrol_TETrace ----
\*EXTENDS AcutronicAcutrol, IOUtils, TLC
\*
\*trace == IODeserialize("AcutronicAcutrol_TTrace_1796573253.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AcutronicAcutrol_TETrace ----
EXTENDS AcutronicAcutrol, TLC

trace == 
    <<
    ([lockDeadlocked |-> FALSE,crashedOnEmptyRecv |-> FALSE]),
    ([lockDeadlocked |-> TRUE,crashedOnEmptyRecv |-> FALSE])
    >>
----


=============================================================================

---- CONFIG AcutronicAcutrol_TTrace_1796573253 ----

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
\* Generated on Sun Dec 06 21:37:34 IST 2026