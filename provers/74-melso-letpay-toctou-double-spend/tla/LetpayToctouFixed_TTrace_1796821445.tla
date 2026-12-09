---- MODULE LetpayToctouFixed_TTrace_1796821445 ----
EXTENDS LetpayToctouFixed, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET LetpayToctouFixed_TEExpression == INSTANCE LetpayToctouFixed_TEExpression
    IN LetpayToctouFixed_TEExpression!expression
----

_trace ==
    LET LetpayToctouFixed_TETrace == INSTANCE LetpayToctouFixed_TETrace
    IN LetpayToctouFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        balance = (3)
        /\
        lockHeld = (FALSE)
        /\
        seenKey = (TRUE)
        /\
        pc2 = ("DONE")
        /\
        pc1 = ("DONE")
    )
----

_init ==
    /\ balance = _TETrace[1].balance
    /\ seenKey = _TETrace[1].seenKey
    /\ lockHeld = _TETrace[1].lockHeld
    /\ pc1 = _TETrace[1].pc1
    /\ pc2 = _TETrace[1].pc2
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ balance  = _TETrace[i].balance
        /\ balance' = _TETrace[j].balance
        /\ seenKey  = _TETrace[i].seenKey
        /\ seenKey' = _TETrace[j].seenKey
        /\ lockHeld  = _TETrace[i].lockHeld
        /\ lockHeld' = _TETrace[j].lockHeld
        /\ pc1  = _TETrace[i].pc1
        /\ pc1' = _TETrace[j].pc1
        /\ pc2  = _TETrace[i].pc2
        /\ pc2' = _TETrace[j].pc2

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LetpayToctouFixed_TTrace_1796821445.json", _TETrace)

=============================================================================

 Note that you can extract this module `LetpayToctouFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LetpayToctouFixed_TEExpression.tla` file takes precedence 
  over the module `LetpayToctouFixed_TEExpression` below).

---- MODULE LetpayToctouFixed_TEExpression ----
EXTENDS LetpayToctouFixed, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `LetpayToctouFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        balance |-> balance
        ,seenKey |-> seenKey
        ,lockHeld |-> lockHeld
        ,pc1 |-> pc1
        ,pc2 |-> pc2
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_balanceUnchanged |-> balance = balance'
        
        \* Format the `balance` variable as Json value.
        \* ,_balanceJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(balance)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_balanceModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].balance # _TETrace[s-1].balance
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE LetpayToctouFixed_TETrace ----
\*EXTENDS LetpayToctouFixed, IOUtils, TLC
\*
\*trace == IODeserialize("LetpayToctouFixed_TTrace_1796821445.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LetpayToctouFixed_TETrace ----
EXTENDS LetpayToctouFixed, TLC

trace == 
    <<
    ([balance |-> 10,lockHeld |-> FALSE,seenKey |-> FALSE,pc2 |-> "IDLE",pc1 |-> "IDLE"]),
    ([balance |-> 3,lockHeld |-> FALSE,seenKey |-> TRUE,pc2 |-> "IDLE",pc1 |-> "DONE"]),
    ([balance |-> 3,lockHeld |-> FALSE,seenKey |-> TRUE,pc2 |-> "DONE",pc1 |-> "DONE"])
    >>
----


=============================================================================

---- CONFIG LetpayToctouFixed_TTrace_1796821445 ----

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
\* Generated on Wed Dec 09 18:34:06 IST 2026