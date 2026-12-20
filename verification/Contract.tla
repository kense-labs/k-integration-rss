---- MODULE Contract ----
\* sync: d08fc12049a3c1d0f33125b250c8244bb8bb0797
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@d08fc12
\* anchor accepted: verification/model.k:5@d08fc12
\* anchor post: verification/model.k:5@d08fc12
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,5,6,10}
Observed == {1,2,5,6,10}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@d08fc12
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
