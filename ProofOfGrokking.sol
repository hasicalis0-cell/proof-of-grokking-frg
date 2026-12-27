// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ProofOfGrokkingVerifier
 * @author Alis Hasić
 * @notice Verifies thermodynamic generalization (Grokking) of neural networks
 *         via Spectral Entropy collapse and Hessian spectral gap closing.
 *         Based on the Mother Theory / FRG-GENERIC framework (2026).
 */
contract ProofOfGrokkingVerifier {
    // Schwellenwerte in 1e18 Festkomma-Arithmetik (WAD) aus Abschnitt 6 des Papers:
    // Delta S_c > 0.5 nats (0.5 * 1e18)
    uint256 public constant MIN_ENTROPY_COLLAPSE = 500000000000000000;
    // lambda_min+ < 0.01 (0.01 * 1e18)
    uint256 public constant MAX_SPECTRAL_GAP = 10000000000000000;

    struct ProofRecord {
        address solver;
        uint256 entropyCollapse;
        uint256 lambdaMinPlus;
        uint256 timestamp;
        bool verified;
    }

    uint256 public bountyPool;
    mapping(bytes32 => ProofRecord) public verifiedModels;

    event TaskFunded(address indexed sponsor, uint256 amount);
    event GrokkingVerified(
        bytes32 indexed modelHash,
        address indexed solver,
        uint256 entropyCollapse,
        uint256 lambdaMinPlus,
        uint256 rewardPaid
    );

    // Auftraggeber zahlen Coins (ETH) als Belohnung in den Vertrag ein
    function fundBounty() external payable {
        require(msg.value > 0, "Must send ETH to fund bounty");
        bountyPool += msg.value;
        emit TaskFunded(msg.sender, msg.value);
    }

    /**
     * @notice Prüft den Off-Chain berechneten Grokking-Beweis und zahlt die Belohnung aus.
     * @param modelHash Eindeutiger Hash des trainierten KI-Modells
     * @param entropyCollapseWad Gemessener Entropie-Kollaps Delta S_c (skaliert mit 1e18)
     * @param lambdaMinPlusWad Kleinster positiver Eigenwert lambda_min+ (skaliert mit 1e18)
     */
    function submitAndVerifyProof(
        bytes32 modelHash,
        uint256 entropyCollapseWad,
        uint256 lambdaMinPlusWad
    ) external returns (bool) {
        require(!verifiedModels[modelHash].verified, "Model already verified");

        // 1. Prüfung: Hat der Entropie-Kollaps stattgefunden? (Delta S_c > 0.5 nats)
        bool entropyCollapsed = entropyCollapseWad > MIN_ENTROPY_COLLAPSE;

        // 2. Prüfung: Ist die spektrale Lücke geschlossen? (lambda_min+ < 0.01)
        bool gapClosed = lambdaMinPlusWad < MAX_SPECTRAL_GAP;

        require(entropyCollapsed && gapClosed, "Grokking criteria not met (NESS attractor not reached)");

        // Beweis dauerhaft auf der Blockchain speichern
        verifiedModels[modelHash] = ProofRecord({
            solver: msg.sender,
            entropyCollapse: entropyCollapseWad,
            lambdaMinPlus: lambdaMinPlusWad,
            timestamp: block.timestamp,
            verified: true
        });

        // Belohnung an den Solver auszahlen (falls Guthaben im Pool ist)
        uint256 reward = bountyPool;
        if (reward > 0) {
            bountyPool = 0;
            (bool success, ) = payable(msg.sender).call{value: reward}("");
            require(success, "Reward transfer failed");
        }

        emit GrokkingVerified(
            modelHash,
            msg.sender,
            entropyCollapseWad,
            lambdaMinPlusWad,
            reward
        );

        return true;
    }
}

