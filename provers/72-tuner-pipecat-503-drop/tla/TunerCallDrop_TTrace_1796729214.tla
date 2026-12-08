---- MODULE TunerCallDrop_TTrace_1796729214 ----
EXTENDS Sequences, TLCExt, Toolbox, TunerCallDrop, Naturals, TLC

_expression ==
    LET TunerCallDrop_TEExpression == INSTANCE TunerCallDrop_TEExpression
    IN TunerCallDrop_TEExpression!expression
----

_trace ==
    LET TunerCallDrop_TETrace == INSTANCE TunerCallDrop_TETrace
    IN TunerCallDrop_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        delivered = (FALSE)
        /\
        recordingIssued = (FALSE)
        /\
        status = ("dropped")
    )
----

_init ==
    /\ status = _TETrace[1].status
    /\ delivered = _TETrace[1].delivered
    /\ recordingIssued = _TETrace[1].recordingIssued
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ status  = _TETrace[i].status
        /\ status' = _TETrace[j].status
        /\ delivered  = _TETrace[i].delivered
        /\ delivered' = _TETrace[j].delivered
        /\ recordingIssued  = _TETrace[i].recordingIssued
        /\ recordingIssued' = _TETrace[j].recordingIssued

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("TunerCallDrop_TTrace_1796729214.json", _TETrace)

=============================================================================

 Note that you can extract this module `TunerCallDrop_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `TunerCallDrop_TEExpression.tla` file takes precedence 
  over the module `TunerCallDrop_TEExpression` below).

---- MODULE TunerCallDrop_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, TunerCallDrop, Naturals, TLC

expression == 
    [
        \* To hide variables of the `TunerCallDrop` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        status |-> status
        ,delivered |-> delivered
        ,recordingIssued |-> recordingIssued
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_statusUnchanged |-> status = status'
        
        \* Format the `status` variable as Json value.
        \* ,_statusJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(status)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_statusModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].status # _TETrace[s-1].status
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE TunerCallDrop_TETrace ----
\*EXTENDS IOUtils, TunerCallDrop, TLC
\*
\*trace == IODeserialize("TunerCallDrop_TTrace_1796729214.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE TunerCallDrop_TETrace ----
EXTENDS TunerCallDrop, TLC

trace == 
    <<
    ([delivered |-> FALSE,recordingIssued |-> FALSE,status |-> "pending"]),
    ([delivered |-> FALSE,recordingIssued |-> FALSE,status |-> "dropped"])
    >>
----


=============================================================================

---- CONFIG TunerCallDrop_TTrace_1796729214 ----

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
\* Generated on Tue Dec 08 16:56:57 IST 2026