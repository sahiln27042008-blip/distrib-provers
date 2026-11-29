---- MODULE LeaderElection_TTrace_1795968440 ----
EXTENDS Sequences, TLCExt, LeaderElection, Toolbox, Naturals, TLC

_expression ==
    LET LeaderElection_TEExpression == INSTANCE LeaderElection_TEExpression
    IN LeaderElection_TEExpression!expression
----

_trace ==
    LET LeaderElection_TETrace == INSTANCE LeaderElection_TETrace
    IN LeaderElection_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        observedRv = ([c1 |-> 1, c2 |-> 2])
        /\
        rv = (2)
        /\
        localClock = ([c1 |-> 1, c2 |-> 4])
        /\
        holder = ("c2")
        /\
        isLeading = ([c1 |-> TRUE, c2 |-> TRUE])
        /\
        observedTime = ([c1 |-> 1, c2 |-> 4])
        /\
        serverRenewTime = (4)
        /\
        observedHolder = ([c1 |-> "c1", c2 |-> "c2"])
    )
----

_init ==
    /\ holder = _TETrace[1].holder
    /\ localClock = _TETrace[1].localClock
    /\ rv = _TETrace[1].rv
    /\ isLeading = _TETrace[1].isLeading
    /\ observedRv = _TETrace[1].observedRv
    /\ serverRenewTime = _TETrace[1].serverRenewTime
    /\ observedTime = _TETrace[1].observedTime
    /\ observedHolder = _TETrace[1].observedHolder
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ holder  = _TETrace[i].holder
        /\ holder' = _TETrace[j].holder
        /\ localClock  = _TETrace[i].localClock
        /\ localClock' = _TETrace[j].localClock
        /\ rv  = _TETrace[i].rv
        /\ rv' = _TETrace[j].rv
        /\ isLeading  = _TETrace[i].isLeading
        /\ isLeading' = _TETrace[j].isLeading
        /\ observedRv  = _TETrace[i].observedRv
        /\ observedRv' = _TETrace[j].observedRv
        /\ serverRenewTime  = _TETrace[i].serverRenewTime
        /\ serverRenewTime' = _TETrace[j].serverRenewTime
        /\ observedTime  = _TETrace[i].observedTime
        /\ observedTime' = _TETrace[j].observedTime
        /\ observedHolder  = _TETrace[i].observedHolder
        /\ observedHolder' = _TETrace[j].observedHolder

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LeaderElection_TTrace_1795968440.json", _TETrace)

=============================================================================

 Note that you can extract this module `LeaderElection_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LeaderElection_TEExpression.tla` file takes precedence 
  over the module `LeaderElection_TEExpression` below).

---- MODULE LeaderElection_TEExpression ----
EXTENDS Sequences, TLCExt, LeaderElection, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `LeaderElection` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        holder |-> holder
        ,localClock |-> localClock
        ,rv |-> rv
        ,isLeading |-> isLeading
        ,observedRv |-> observedRv
        ,serverRenewTime |-> serverRenewTime
        ,observedTime |-> observedTime
        ,observedHolder |-> observedHolder
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_holderUnchanged |-> holder = holder'
        
        \* Format the `holder` variable as Json value.
        \* ,_holderJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(holder)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_holderModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].holder # _TETrace[s-1].holder
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE LeaderElection_TETrace ----
\*EXTENDS IOUtils, LeaderElection, TLC
\*
\*trace == IODeserialize("LeaderElection_TTrace_1795968440.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LeaderElection_TETrace ----
EXTENDS LeaderElection, TLC

trace == 
    <<
    ([observedRv |-> [c1 |-> 0, c2 |-> 0],rv |-> 0,localClock |-> [c1 |-> 1, c2 |-> 1],holder |-> "none",isLeading |-> [c1 |-> FALSE, c2 |-> FALSE],observedTime |-> [c1 |-> 0, c2 |-> 0],serverRenewTime |-> 0,observedHolder |-> [c1 |-> "none", c2 |-> "none"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 0],rv |-> 1,localClock |-> [c1 |-> 1, c2 |-> 1],holder |-> "c1",isLeading |-> [c1 |-> TRUE, c2 |-> FALSE],observedTime |-> [c1 |-> 1, c2 |-> 0],serverRenewTime |-> 1,observedHolder |-> [c1 |-> "c1", c2 |-> "none"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 1],rv |-> 1,localClock |-> [c1 |-> 1, c2 |-> 1],holder |-> "c1",isLeading |-> [c1 |-> TRUE, c2 |-> FALSE],observedTime |-> [c1 |-> 1, c2 |-> 1],serverRenewTime |-> 1,observedHolder |-> [c1 |-> "c1", c2 |-> "c1"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 1],rv |-> 1,localClock |-> [c1 |-> 1, c2 |-> 2],holder |-> "c1",isLeading |-> [c1 |-> TRUE, c2 |-> FALSE],observedTime |-> [c1 |-> 1, c2 |-> 1],serverRenewTime |-> 1,observedHolder |-> [c1 |-> "c1", c2 |-> "c1"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 1],rv |-> 1,localClock |-> [c1 |-> 1, c2 |-> 3],holder |-> "c1",isLeading |-> [c1 |-> TRUE, c2 |-> FALSE],observedTime |-> [c1 |-> 1, c2 |-> 1],serverRenewTime |-> 1,observedHolder |-> [c1 |-> "c1", c2 |-> "c1"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 1],rv |-> 1,localClock |-> [c1 |-> 1, c2 |-> 4],holder |-> "c1",isLeading |-> [c1 |-> TRUE, c2 |-> FALSE],observedTime |-> [c1 |-> 1, c2 |-> 1],serverRenewTime |-> 1,observedHolder |-> [c1 |-> "c1", c2 |-> "c1"]]),
    ([observedRv |-> [c1 |-> 1, c2 |-> 2],rv |-> 2,localClock |-> [c1 |-> 1, c2 |-> 4],holder |-> "c2",isLeading |-> [c1 |-> TRUE, c2 |-> TRUE],observedTime |-> [c1 |-> 1, c2 |-> 4],serverRenewTime |-> 4,observedHolder |-> [c1 |-> "c1", c2 |-> "c2"]])
    >>
----


=============================================================================

---- CONFIG LeaderElection_TTrace_1795968440 ----
CONSTANTS
    Clients = { "c1" , "c2" }
    LeaseDuration = 3
    RenewDeadline = 2
    MaxTime = 8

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
\* Generated on Sun Nov 29 21:37:23 IST 2026