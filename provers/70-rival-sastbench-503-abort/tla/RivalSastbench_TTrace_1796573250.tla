---- MODULE RivalSastbench_TTrace_1796573250 ----
EXTENDS Sequences, TLCExt, RivalSastbench, Toolbox, Naturals, TLC

_expression ==
    LET RivalSastbench_TEExpression == INSTANCE RivalSastbench_TEExpression
    IN RivalSastbench_TEExpression!expression
----

_trace ==
    LET RivalSastbench_TETrace == INSTANCE RivalSastbench_TETrace
    IN RivalSastbench_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        trajectoryAborted = (TRUE)
    )
----

_init ==
    /\ trajectoryAborted = _TETrace[1].trajectoryAborted
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ trajectoryAborted  = _TETrace[i].trajectoryAborted
        /\ trajectoryAborted' = _TETrace[j].trajectoryAborted

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("RivalSastbench_TTrace_1796573250.json", _TETrace)

=============================================================================

 Note that you can extract this module `RivalSastbench_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `RivalSastbench_TEExpression.tla` file takes precedence 
  over the module `RivalSastbench_TEExpression` below).

---- MODULE RivalSastbench_TEExpression ----
EXTENDS Sequences, TLCExt, RivalSastbench, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `RivalSastbench` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        trajectoryAborted |-> trajectoryAborted
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_trajectoryAbortedUnchanged |-> trajectoryAborted = trajectoryAborted'
        
        \* Format the `trajectoryAborted` variable as Json value.
        \* ,_trajectoryAbortedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(trajectoryAborted)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_trajectoryAbortedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].trajectoryAborted # _TETrace[s-1].trajectoryAborted
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE RivalSastbench_TETrace ----
\*EXTENDS IOUtils, RivalSastbench, TLC
\*
\*trace == IODeserialize("RivalSastbench_TTrace_1796573250.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE RivalSastbench_TETrace ----
EXTENDS RivalSastbench, TLC

trace == 
    <<
    ([trajectoryAborted |-> FALSE]),
    ([trajectoryAborted |-> TRUE])
    >>
----


=============================================================================

---- CONFIG RivalSastbench_TTrace_1796573250 ----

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
\* Generated on Sun Dec 06 21:37:31 IST 2026