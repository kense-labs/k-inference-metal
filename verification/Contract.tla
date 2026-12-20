---- MODULE Contract ----
\* sync: 1384ce6448b0a2906750d7605c6f2b087401c3fb
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@1384ce6
\* anchor accepted: verification/model.k:6@1384ce6
\* anchor post: verification/model.k:6@1384ce6
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,5,7,8}
Observed == {4,5,7,8}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@1384ce6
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
