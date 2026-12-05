---- MODULE AriesBotonicWebhook_TTrace_1796478392 ----
EXTENDS Sequences, TLCExt, AriesBotonicWebhook, Toolbox, Naturals, TLC

_expression ==
    LET AriesBotonicWebhook_TEExpression == INSTANCE AriesBotonicWebhook_TEExpression
    IN AriesBotonicWebhook_TEExpression!expression
----

_trace ==
    LET AriesBotonicWebhook_TETrace == INSTANCE AriesBotonicWebhook_TETrace
    IN AriesBotonicWebhook_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        hung = (FALSE)
        /\
        delivered = (2)
    )
----

_init ==
    /\ hung = _TETrace[1].hung
    /\ delivered = _TETrace[1].delivered
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ hung  = _TETrace[i].hung
        /\ hung' = _TETrace[j].hung
        /\ delivered  = _TETrace[i].delivered
        /\ delivered' = _TETrace[j].delivered

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AriesBotonicWebhook_TTrace_1796478392.json", _TETrace)

=============================================================================

 Note that you can extract this module `AriesBotonicWebhook_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AriesBotonicWebhook_TEExpression.tla` file takes precedence 
  over the module `AriesBotonicWebhook_TEExpression` below).

---- MODULE AriesBotonicWebhook_TEExpression ----
EXTENDS Sequences, TLCExt, AriesBotonicWebhook, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AriesBotonicWebhook` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        hung |-> hung
        ,delivered |-> delivered
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_hungUnchanged |-> hung = hung'
        
        \* Format the `hung` variable as Json value.
        \* ,_hungJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(hung)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_hungModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].hung # _TETrace[s-1].hung
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AriesBotonicWebhook_TETrace ----
\*EXTENDS IOUtils, AriesBotonicWebhook, TLC
\*
\*trace == IODeserialize("AriesBotonicWebhook_TTrace_1796478392.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AriesBotonicWebhook_TETrace ----
EXTENDS AriesBotonicWebhook, TLC

trace == 
    <<
    ([hung |-> FALSE,delivered |-> 0]),
    ([hung |-> FALSE,delivered |-> 2])
    >>
----


=============================================================================

---- CONFIG AriesBotonicWebhook_TTrace_1796478392 ----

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
\* Generated on Sat Dec 05 19:16:33 IST 2026