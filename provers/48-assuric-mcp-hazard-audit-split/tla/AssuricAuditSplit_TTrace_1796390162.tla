---- MODULE AssuricAuditSplit_TTrace_1796390162 ----
EXTENDS Sequences, AssuricAuditSplit, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET AssuricAuditSplit_TEExpression == INSTANCE AssuricAuditSplit_TEExpression
    IN AssuricAuditSplit_TEExpression!expression
----

_trace ==
    LET AssuricAuditSplit_TETrace == INSTANCE AssuricAuditSplit_TETrace
    IN AssuricAuditSplit_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        auditAppends = (0)
        /\
        hazardWrites = (1)
    )
----

_init ==
    /\ auditAppends = _TETrace[1].auditAppends
    /\ hazardWrites = _TETrace[1].hazardWrites
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ auditAppends  = _TETrace[i].auditAppends
        /\ auditAppends' = _TETrace[j].auditAppends
        /\ hazardWrites  = _TETrace[i].hazardWrites
        /\ hazardWrites' = _TETrace[j].hazardWrites

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AssuricAuditSplit_TTrace_1796390162.json", _TETrace)

=============================================================================

 Note that you can extract this module `AssuricAuditSplit_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AssuricAuditSplit_TEExpression.tla` file takes precedence 
  over the module `AssuricAuditSplit_TEExpression` below).

---- MODULE AssuricAuditSplit_TEExpression ----
EXTENDS Sequences, AssuricAuditSplit, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AssuricAuditSplit` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        auditAppends |-> auditAppends
        ,hazardWrites |-> hazardWrites
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_auditAppendsUnchanged |-> auditAppends = auditAppends'
        
        \* Format the `auditAppends` variable as Json value.
        \* ,_auditAppendsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(auditAppends)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_auditAppendsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].auditAppends # _TETrace[s-1].auditAppends
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AssuricAuditSplit_TETrace ----
\*EXTENDS IOUtils, AssuricAuditSplit, TLC
\*
\*trace == IODeserialize("AssuricAuditSplit_TTrace_1796390162.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AssuricAuditSplit_TETrace ----
EXTENDS AssuricAuditSplit, TLC

trace == 
    <<
    ([auditAppends |-> 0,hazardWrites |-> 0]),
    ([auditAppends |-> 0,hazardWrites |-> 1])
    >>
----


=============================================================================

---- CONFIG AssuricAuditSplit_TTrace_1796390162 ----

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
\* Generated on Fri Dec 04 18:46:04 IST 2026