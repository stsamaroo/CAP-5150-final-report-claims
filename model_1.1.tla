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

LeakToPublic ==
  /\ stage = "Process"
  /\ stage' = "PublicOutput"
  /\ dataType' = dataType

Stutter ==
  /\ stage \in {"Store", "PublicOutput"}
  /\ UNCHANGED <<stage, dataType>>

Next ==
  \/ ToProcess
  \/ ToStore
  \/ LeakToPublic
  \/ Stutter

ConfidentialityHold ==
  ~(dataType = "Sensitive" /\ stage = "PublicOutput")

=============================================================================
