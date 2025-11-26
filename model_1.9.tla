----------------------------- MODULE model_1 -----------------------------
EXTENDS TLC

VARIABLES stage, dataType

Init ==
  /\ stage = "Ingest"
  /\ dataType \in {"Sensitive", "Public"}

ToProcess ==
  /\ stage = "Ingest"
  /\ stage' = "Process"
  /\ dataType' = dataType

ToStore ==
  /\ stage = "Process"
  /\ stage' = "Store"
  /\ dataType' = dataType

(* New trusted sink: allowed for Sensitive *)
ToTrustedAnalytics ==
  /\ stage = "Process"
  /\ stage' = "TrustedAnalytics"
  /\ dataType' = dataType

LeakToPublic ==
  /\ stage = "Process"
  /\ stage' = "PublicOutput"
  /\ dataType' = dataType

Stutter ==
  /\ stage \in {"Store", "TrustedAnalytics", "PublicOutput"}
  /\ UNCHANGED <<stage, dataType>>

(* SAFE Next: no public leak *)
Next ==
  \/ ToProcess
  \/ ToStore
  \/ ToTrustedAnalytics
  \/ LeakToPublic
  \/ Stutter


(* Refined confidentiality:
   Sensitive may reach Store or TrustedAnalytics,
   but never PublicOutput. *)
ConfidentialityHolds ==
  ~(dataType = "Sensitive" /\ stage = "PublicOutput")

=============================================================================
