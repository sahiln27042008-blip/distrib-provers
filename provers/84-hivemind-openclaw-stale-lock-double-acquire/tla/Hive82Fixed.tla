---- MODULE Hive82Fixed ----
EXTENDS Naturals, FiniteSets
\* lock: 0=none 1=stale file 2,3=owner worker id
\* pc: 0=start 1=saw stale 2=unlinked 3=acquired 4=failed
W == {2, 3}
VARIABLES lock, pc, held
vars == <<lock, pc, held>>
Init == lock = 1 /\ pc = [w \in W |-> 0] /\ held = {}
Read(w) == pc[w] = 0 /\ lock = 1 /\ pc' = [pc EXCEPT ![w] = 1] /\ UNCHANGED <<lock, held>>
Unlink(w) == pc[w] = 1 /\ UNCHANGED held /\ IF lock = 1 THEN (lock' = 0 /\ pc' = [pc EXCEPT ![w] = 2]) ELSE (lock' = lock /\ pc' = [pc EXCEPT ![w] = 4])
Acquire(w) == pc[w] = 2 /\ lock = 0 /\ lock' = w /\ held' = held \cup {w} /\ pc' = [pc EXCEPT ![w] = 3]
Fail(w) == pc[w] = 2 /\ lock # 0 /\ pc' = [pc EXCEPT ![w] = 4] /\ UNCHANGED <<lock, held>>
Done == (\A w \in W : pc[w] >= 3) /\ UNCHANGED vars
Direct(w) == pc[w] = 0 /\ lock = 0 /\ lock' = w /\ held' = held \cup {w} /\ pc' = [pc EXCEPT ![w] = 3]
Skip(w) == pc[w] = 0 /\ lock >= 2 /\ pc' = [pc EXCEPT ![w] = 4] /\ UNCHANGED <<lock, held>>
Next == (\E w \in W : Read(w) \/ Unlink(w) \/ Acquire(w) \/ Fail(w) \/ Direct(w) \/ Skip(w)) \/ Done
Spec == Init /\ [][Next]_vars
MutualExclusion == Cardinality(held) <= 1
====
