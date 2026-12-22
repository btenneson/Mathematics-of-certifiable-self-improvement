# Distributed Oracular Network 001 — Brian Tenneson's research program

[![Lean DON 001](https://github.com/btenneson/Mathematics-of-certifiable-self-improvement/actions/workflows/lean-don.yml/badge.svg?branch=main)](https://github.com/btenneson/Mathematics-of-certifiable-self-improvement/actions/workflows/lean-don.yml)

[Research note](Distributed_Oracular_Network_001.pdf) · [Lean source](DistributedOracle.lean) · [Downloadable proof package](https://github.com/btenneson/Mathematics-of-certifiable-self-improvement/raw/main/proofs/don-001/Distributed_Oracular_Network_Lean_001.zip) · [Recorded output](verification.txt)

The badge links to GitHub Actions. Each run checks the source in this directory and compares the five printed axiom reports with the recorded output. The ZIP is the original release.

Prepared with ChatGPT, 22 December 2026. Use Lean 4.12.0 with Std only.
From the extracted directory run

    lean DistributedOracle.lean

Compare the five axiom reports with verification.txt. No Mathlib or network service is needed once this toolchain is installed.

## Reading the result

* distributed_minimum gives a single uniform connected decoder, empty ignorance, failure of both properties for each isolated bank, and the exact individual ignorance sets.
* every_world establishes the stronger ambiguity statement at each actual input.
* unbounded_ignorance witnesses a fresh ambiguous index above any proposed bound.
* certified and sound cover acceptance and correctness of the two-bit receipt. The checker can consult the authoritative lists. It is not an authentication protocol.

The finite lists are a model of independent private facts, not a general theorem prover. The history H is any fixed finite list of disclosed indices, with no extra messages or side channels. The ledger exposes even the full receipts at those indices. Neither list has a public bound on its entries. The connected decoder asks for both membership bits at query time. An isolated bank cannot call it. The model has no time bound beyond termination.

For a concrete example take A = [2,7], B = [7], and H = [7]. At 2 the answer is false. Changing B to [7,2] preserves A's information and makes the answer true. Changing A to [7] instead preserves B's information and also makes it true. At 7 both banks know the answer from the ledger.

No claim about unrestricted computability, endogenous learning, speedup over centralized access, or uniqueness of escrow follows.
