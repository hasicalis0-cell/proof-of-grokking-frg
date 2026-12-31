# Proof-of-Grokking Protocol — Specification v2 (Attestation Model)

**Repository:** `proof-of-grokking-frg`  
**Contract Target:** `ProofOfGrokkingVerifierV2` (Solidity `^0.8.20`)  
**Status:** Draft / Specification

---

## 1. Purpose

Version 1 (`ProofOfGrokkingVerifier`) validates submitted thermodynamic thresholds on-chain, but trusts the caller to provide honest values. On a live network with real bounty payouts, any caller could submit fabricated numbers.

Version 2 introduces **Task Binding** and **Verifier Attestation** to prevent fabricated submissions, replay attacks, and front-running/proof theft, while keeping on-chain gas costs low.

---

## 2. Roles

- **Sponsor / Creator:** Creates a verification task (`taskId`) and deposits the bounty (`reward`) into the smart contract.
- **Solver:** Trains the model off-chain, computes the Hessian spectrum and spectral entropy collapse, generates `grokking_proof.json`, and submits the proof for their own address (`msg.sender`).
- **Verifier Signer:** A dedicated, separate key or evaluation service (e.g., independent auditor or TEE runner) that verifies an off-chain run and cryptographically signs the resulting metrics.

---

## 3. Task Data Structure

Each bounty task is stored on-chain under a unique `taskId` (`bytes32`) with the following required fields:

| Field | Type | Description |
| :--- | :--- | :--- |
| `datasetHash` | `bytes32` | Hash of the training and evaluation dataset splits. |
| `codeHash` | `bytes32` | Hash of the solver script, architecture, and training configuration. |
| `reward` | `uint256` | Payout amount in Wei locked for this task. |
| `deadline` | `uint64` | Unix timestamp after which proof submissions are rejected. |
| `open` | `bool` | Indicates whether the task is still open for verified submissions. |

---

## 4. Thermodynamic Verification Thresholds

Unchanged from v1 (`1e18` fixed-point / WAD arithmetic):

- `MIN_ENTROPY_COLLAPSE = 5e17` ($\Delta S_c > 0.5\text{ nats}$)
- `MAX_SPECTRAL_GAP = 1e16` ($\lambda_{\min}^+ < 0.01$)

A submission is valid only if both inequalities are strictly satisfied.

---

## 5. Anti-Fraud & Security Rules

1. **Solver Binding:** The verifier signature binds to the submitting `solver` (`msg.sender`). Another address cannot intercept and claim someone else's proof.
2. **Chain & Contract Binding:** `block.chainid` and `address(this)` are included in the signed digest, preventing cross-chain and cross-contract replay attacks.
3. **Uniqueness (No Replay):**
   - Each signed `digest` is recorded in `usedDigests` and cannot be reused.
   - Each pair `(taskId, modelHash)` can only be verified once (`proofKey = keccak256(abi.encodePacked(taskId, modelHash))`).
4. **Deadline Enforcement:** Submissions are rejected once `block.timestamp > deadline` (both at task level and signature level).

---

## 6. Trust Assumptions

Because Hessian eigenvalue computation is currently too expensive to verify trustlessly in a zero-knowledge circuit on-chain, v2 relies on the honesty and key security of the designated `verifierSigner`. In production, this role should be migrated to a hardware-attested enclave (TEE), multi-sig/quorum attestation, or a zkML verifier (v3+).

---

## 7. Control Check

- [ ] `SPEC_V2.md` is saved in the root of `proof-of-grokking-frg`.
- [ ] All roles, required task fields, thresholds, anti-fraud rules, and trust assumptions are clearly documented for reviewers.
