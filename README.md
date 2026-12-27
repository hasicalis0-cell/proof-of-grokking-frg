# Proof-of-Grokking: FRG & GENERIC Verification Protocol for AI

**Author:** Alis Hasić  
**Theoretical Foundations:**  
* *From Fixed Points to Scaling Laws: A Parameter-Free Prediction of Grokking Phase Transitions in Large Language Models Using the Functional Renormalization Group* (2026)
* *The Cosmology of the Living Cell: A Unified Biological Model of the Observable Universe as a Human Cell*
* Ai.vixra.org: [https://ai.vixra.org/abs/2601.0069
* Zenodo DOI: [10.5281/zenodo.23995325](https://doi.org)](https://doi.org/10.5281/zenodo.20649888) )

---

## Overview

In decentralized AI (DeAI), verifying that a neural network has genuinely **generalized** (rather than merely memorized training data) is a critical unsolved problem. 

This repository provides a **mathematically closed, parameter-free verification standard ("Proof-of-Grokking")** derived from the Functional Renormalization Group (FRG) and the GENERIC formalism for Non-Equilibrium Steady States (NESS). Instead of uploading heavy model weights on-chain, off-chain solvers compute the Hessian eigenvalue spectrum and submit a lightweight thermodynamic certificate to an EVM smart contract.

### On-Chain Verification Criteria
A model is certified as having reached the stable NESS generalization attractor if and only if:
1. **Hessian Spectral Gap Closing (Theorem 6.1):** $\lambda_{\min}^+(t_c) < 10^{-2}$
2. **Discontinuous Spectral Entropy Collapse (Theorem 6.3):** $\Delta S_c = S_s[\mathcal{H}](t_c^-) - S_s[\mathcal{H}](t_c^+) > 0.5\text{ nats}$

---

## Repository Structure

* `proof_of_grokking.py` – PyTorch reference implementation demonstrating the Grokking phase transition on modular arithmetic, computing the exact Hessian spectrum, Spectral Entropy $S_s[\mathcal{H}]$, and exporting `grokking_proof.json`.
* `ProofOfGrokking.sol` – Solidity smart contract (EVM / Base compatible) that verifies the spectral entropy collapse on-chain and automatically releases coin bounties to the solver.
* `README.md` – Documentation and theoretical background.

---

## Quickstart (Off-Chain Solver)

1. Install dependencies:
   ```bash
   pip install torch numpy
   ```

2. Run the reference training and proof generator:
   ```bash
   python3 proof_of_grokking.py
   ```

3. The script outputs `grokking_proof.json` containing the `1e18`-scaled (`WAD`) values ready for submission to `ProofOfGrokkingVerifier.sol`.

