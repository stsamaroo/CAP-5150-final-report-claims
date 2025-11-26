Cloud Confidentiality Formal Verification

This repository contains all of the models, files, and outputs I created for my project on formally analyzing confidentiality in cloud data pipelines. I work with cloud solutions (mainly AWS and Azure), and I’ve actually seen variations of this problem appear in real systems—usually because a component forwards data to the wrong place or an IAM role ends up being more permissive than intended. That made this topic an easy choice. I wanted to see how well formal tools like TLA+ and Alloy could capture the kinds of issues that show up in practice and whether they could catch mistakes before deployment.

The directory layout is:

tla-models/
    model_1.1.tla
    model_1.2.tla
    model_1.3.tla
    model_1.4.tla
    model_1.5.tla
    model_1.6.tla
    model_1.7.tla
    model_1.8.tla
    model_1.9.tla

alloy/
    structural_model.als
    alloy_output.als
    alloy_instance.png

doc/
    final_report.pdf
    figures/


The TLA+ models represent different versions of a simple cloud data pipeline (Ingest → Process → Store → TrustedAnalytics/PublicOutput). Each version focuses on whether Sensitive data can reach an unauthorized endpoint. Sensitive and Public are the two data classifications modeled. The key rule is that Sensitive data should never reach PublicOutput, which represents a public-facing sink such as a shared bucket or API. I created both safe and unsafe versions so I could compare TLC’s results. In the unsafe versions, TLC returns a counterexample trace that shows exactly how Sensitive data leaks. After removing the problematic transition, TLC verifies that the confidentiality invariant holds. All results—including state counts and invariant status—are shown in the final report.

The Alloy model handles the structural side: who can access what. It models three user types (Admin, Analyst, Guest) and four components. The confidentiality requirement here is that Guest should not have access to TrustedAnalytics, which is meant to represent an internal analytics environment. I intentionally introduced a misconfiguration so Alloy could generate a counterexample. The resulting instance (saved as alloy_instance.png) shows Guest incorrectly mapped to TrustedAnalytics. This is very similar to IAM mistakes that happen in AWS/Azure when a public or low-trust identity inherits privileges it shouldn’t have.

To reproduce the TLA+ results, open any file in the tla-models/ directory using the TLA+ Toolbox. Create a TLC model, set Init and Next, and add the ConfidentialityHolds invariant. Running TLC will output the same results used in the report. To reproduce the Alloy results, open structural_model.als in the Alloy Analyzer and click Run. Alloy should immediately produce a counterexample instance.

The doc/ directory includes the final project report with all methodology, figures, results, and explanations. The models in this repository directly match what was used to generate the data and figures in the report, so anyone reviewing the project can rerun and validate everything independently.