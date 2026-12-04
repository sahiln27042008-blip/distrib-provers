---- MODULE ThermosphrHandback_TTrace_1796407843 ----
EXTENDS ThermosphrHandback, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET ThermosphrHandback_TEExpression == INSTANCE ThermosphrHandback_TEExpression
    IN ThermosphrHandback_TEExpression!expression
----

_trace ==
    LET ThermosphrHandback_TETrace == INSTANCE ThermosphrHandback_TETrace
    IN ThermosphrHandback_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        mpcWroteAfterHandback = (TRUE)
        /\
        handedBack = (TRUE)
    )
----

_init ==
    /\ handedBack = _TETrace[1].handedBack
    /\ mpcWroteAfterHandback = _TETrace[1].mpcWroteAfterHandback
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ handedBack  = _TETrace[i].handedBack
        /\ handedBack' = _TETrace[j].handedBack
        /\ mpcWroteAfterHandback  = _TETrace[i].mpcWroteAfterHandback
        /\ mpcWroteAfterHandback' = _TETrace[j].mpcWroteAfterHandback

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("ThermosphrHandback_TTrace_1796407843.json", _TETrace)

=============================================================================

 Note that you can extract this module `ThermosphrHandback_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `ThermosphrHandback_TEExpression.tla` file takes precedence 
  over the module `ThermosphrHandback_TEExpression` below).

---- MODULE ThermosphrHandback_TEExpression ----
EXTENDS ThermosphrHandback, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `ThermosphrHandback` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        handedBack |-> handedBack
        ,mpcWroteAfterHandback |-> mpcWroteAfterHandback
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_handedBackUnchanged |-> handedBack = handedBack'
        
        \* Format the `handedBack` variable as Json value.
        \* ,_handedBackJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(handedBack)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_handedBackModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].handedBack # _TETrace[s-1].handedBack
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE ThermosphrHandback_TETrace ----
\*EXTENDS ThermosphrHandback, IOUtils, TLC
\*
\*trace == IODeserialize("ThermosphrHandback_TTrace_1796407843.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE ThermosphrHandback_TETrace ----
EXTENDS ThermosphrHandback, TLC

trace == 
    <<
    ([mpcWroteAfterHandback |-> FALSE,handedBack |-> FALSE]),
    ([mpcWroteAfterHandback |-> FALSE,handedBack |-> TRUE]),
    ([mpcWroteAfterHandback |-> TRUE,handedBack |-> TRUE])
    >>
----


=============================================================================

---- CONFIG ThermosphrHandback_TTrace_1796407843 ----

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
\* Generated on Fri Dec 04 23:40:44 IST 2026