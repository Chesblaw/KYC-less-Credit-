// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title CreditScore
 * @notice A minimal and safe on-chain credit scoring system.
 * @dev Uses role-based access, pausable operations, and safe arithmetic.
 */

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract CreditScore is AccessControl, ReentrancyGuard, Pausable {

    bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");
    bytes32 public constant ORACLE_ROLE = keccak256("ORACLE_ROLE");

    uint16 public constant MIN_SCORE = 300;
    uint16 public constant MAX_SCORE = 850;
    uint16 public constant DEFAULT_SCORE = 500;

    struct ScoreProfile {
        uint256 userId;
        uint16 score;
        uint8 riskLevel;
        uint64 lastUpdated;
        bool hasDeFiActivity;
        bool hasOffChainData;
        uint256 txCount;
        uint256 totalVolume;
    }

    mapping(address => ScoreProfile) private _profiles;
    mapping(address => mapping(string => uint256)) private _providerScores;

    event ProfileCreated(address indexed user, uint16 initialScore);
    event ScoreUpdated(address indexed user, uint16 oldScore, uint16 newScore, uint8 riskLevel);
    event ActivityAdded(address indexed user, uint256 txCount, uint256 totalVolume);
    event ProviderScoreSet(address indexed user, string provider, uint256 providerScore);

    constructor(address admin) {
        require(admin != address(0), "CreditScore: invalid admin");
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(ADMIN_ROLE, admin);
        _grantRole(ORACLE_ROLE, admin);
    }

    modifier onlyOracle() {
        require(hasRole(ORACLE_ROLE, msg.sender), "CreditScore: not oracle");
        _;
    }

    function initializeProfile(address user) external nonReentrant whenNotPaused onlyOracle {
        require(user != address(0), "CreditScore: zero address");
        require(_profiles[user].userId == 0, "CreditScore: already initialized");

        _profiles[user] = ScoreProfile({
            userId: uint256(uint160(user)),
            score: DEFAULT_SCORE,
            riskLevel: _riskFromScore(DEFAULT_SCORE),
            lastUpdated: uint64(block.timestamp),
            hasDeFiActivity: false,
            hasOffChainData: false,
            txCount: 0,
            totalVolume: 0
        });

        emit ProfileCreated(user, DEFAULT_SCORE);
    }

    function addDeFiActivity(address user, uint32 txCount, uint256 volume)
        external
        nonReentrant
        whenNotPaused
        onlyOracle
    {
        ScoreProfile storage profile = _requireProfile(user);
        profile.txCount += txCount;
        profile.totalVolume += volume;
        profile.hasDeFiActivity = true;

        _recalculateScore(user);
        emit ActivityAdded(user, txCount, volume);
    }

    function addProviderScore(address user, string calldata provider, uint256 score)
        external
        nonReentrant
        whenNotPaused
        onlyOracle
    {
        require(score >= MIN_SCORE && score <= MAX_SCORE, "CreditScore: invalid range");
        ScoreProfile storage profile = _requireProfile(user);

        _providerScores[user][provider] = score;
        profile.hasOffChainData = true;

        _recalculateScore(user);
        emit ProviderScoreSet(user, provider, score);
    }

    function _recalculateScore(address user) internal {
        ScoreProfile storage p = _profiles[user];
        uint16 oldScore = p.score;

        uint256 weighted = uint256(DEFAULT_SCORE) * 1000;
        uint256 totalWeight = 1000;

        if (p.hasDeFiActivity) {
            uint16 defiScore = _calculateDeFiScore(p.txCount, p.totalVolume);
            weighted += uint256(defiScore) * 3000;
            totalWeight += 3000;
        }

        if (p.hasOffChainData) {
            uint16 providerAvg = _averageProviderScore(user);
            weighted += uint256(providerAvg) * 4000;
            totalWeight += 4000;
        }

        uint256 rawScore = weighted / totalWeight;
        if (rawScore < MIN_SCORE) rawScore = MIN_SCORE;
        if (rawScore > MAX_SCORE) rawScore = MAX_SCORE;

        uint16 newScore = uint16(rawScore);
        p.score = newScore;
        p.riskLevel = _riskFromScore(newScore);
        p.lastUpdated = uint64(block.timestamp);

        emit ScoreUpdated(user, oldScore, newScore, p.riskLevel);
    }

    function _calculateDeFiScore(uint256 txCount, uint256 volume) internal pure returns (uint16) {
        uint256 base = DEFAULT_SCORE;
        if (txCount > 1000) base += 100;
        else if (txCount > 100) base += 50;
        else if (txCount > 10) base += 25;

        if (volume > 1e24) base += 100;
        else if (volume > 1e23) base += 50;
        else if (volume > 1e22) base += 25;

        if (base > MAX_SCORE) base = MAX_SCORE;
        return uint16(base);
    }

    function _averageProviderScore(address user) internal view returns (uint16) {
        string[3] memory defaults = ["experian", "equifax", "transunion"];
        uint256 total;
        uint256 count;

        for (uint256 i; i < defaults.length; ++i) {
            uint256 s = _providerScores[user][defaults[i]];
            if (s > 0) {
                total += s;
                count++;
            }
        }

        if (count == 0) return DEFAULT_SCORE;
        return uint16(total / count);
    }

    function _riskFromScore(uint16 score) internal pure returns (uint8) {
        if (score >= 750) return 1;
        if (score >= 650) return 3;
        if (score >= 550) return 5;
        if (score >= 450) return 7;
        return 9;
    }

    function _requireProfile(address user) internal view returns (ScoreProfile storage) {
        ScoreProfile storage p = _profiles[user];
        require(p.userId != 0, "CreditScore: profile missing");
        return p;
    }

    function getProfile(address user) external view returns (ScoreProfile memory) {
        return _profiles[user];
    }

    function pause() external onlyRole(ADMIN_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(ADMIN_ROLE) {
        _unpause();
    }
}
