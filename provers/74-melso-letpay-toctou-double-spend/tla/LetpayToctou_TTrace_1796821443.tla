---- MODULE LetpayToctou_TTrace_1796821443 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, LetpayToctou

_expression ==
    LET LetpayToctou_TEExpression == INSTANCE LetpayToctou_TEExpression
    IN LetpayToctou_TEExpression!expression
----

_trace ==
    LET LetpayToctou_TETrace == INSTANCE LetpayToctou_TETrace
    IN LetpayToctou_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        snap2 = (10)
        /\
        balance = (-4)
        /\
        pc2 = ("DONE")
        /\
        snap1 = (10)
        /\
        pc1 = ("DONE")
    )
----

_init ==
    /\ balance = _TETrace[1].balance
    /\ snap1 = _TETrace[1].snap1
    /\ snap2 = _TETrace[1].snap2
    /\ pc1 = _TETrace[1].pc1
    /\ pc2 = _TETrace[1].pc2
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ balance  = _TETrace[i].balance
        /\ balance' = _TETrace[j].balance
        /\ snap1  = _TETrace[i].snap1
        /\ snap1' = _TETrace[j].snap1
        /\ snap2  = _TETrace[i].snap2
        /\ snap2' = _TETrace[j].snap2
        /\ pc1  = _TETrace[i].pc1
        /\ pc1' = _TETrace[j].pc1
        /\ pc2  = _TETrace[i].pc2
        /\ pc2' = _TETrace[j].pc2

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LetpayToctou_TTrace_1796821443.json", _TETrace)

=============================================================================

 Note that you can extract this module `LetpayToctou_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LetpayToctou_TEExpression.tla` file takes precedence 
  over the module `LetpayToctou_TEExpression` below).

---- MODULE LetpayToctou_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, LetpayToctou

expression == 
    [
        \* To hide variables of the `LetpayToctou` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        balance |-> balance
        ,snap1 |-> snap1
        ,snap2 |-> snap2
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
\*---- MODULE LetpayToctou_TETrace ----
\*EXTENDS IOUtils, TLC, LetpayToctou
\*
\*trace == IODeserialize("LetpayToctou_TTrace_1796821443.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LetpayToctou_TETrace ----
EXTENDS TLC, LetpayToctou

trace == 
    <<
    ([snap2 |-> 0,balance |-> 10,pc2 |-> "READ",snap1 |-> 0,pc1 |-> "READ"]),
    ([snap2 |-> 0,balance |-> 10,pc2 |-> "READ",snap1 |-> 10,pc1 |-> "COMMIT"]),
    ([snap2 |-> 10,balance |-> 10,pc2 |-> "COMMIT",snap1 |-> 10,pc1 |-> "COMMIT"]),
    ([snap2 |-> 10,balance |-> 3,pc2 |-> "COMMIT",snap1 |-> 10,pc1 |-> "DONE"]),
    ([snap2 |-> 10,balance |-> -4,pc2 |-> "DONE",snap1 |-> 10,pc1 |-> "DONE"])
    >>
----


=============================================================================

---- CONFIG LetpayToctou_TTrace_1796821443 ----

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
\* Generated on Wed Dec 09 18:34:05 IST 2026