// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface IProfileRegistry {
    function getProfile(string calldata username) external view returns (address owner, string memory ipfsHash, uint256 createdAt, uint256 updatedAt);
    function calculateProfileFees(string calldata username, uint256 amount) external view returns (uint256 creatorAmount, uint256 platformFeeAmount);
    function usernameExists(string calldata username) external view returns (bool);
    function ownerToUsername(address owner) external view returns (string memory);
    function recordEarnings(address creator, address token, uint256 amount) external;
}

/**
 * @title RelynkProcessor
 * @dev Processes payments for off-chain created links through cryptographic signature validation
 * Supports: donations, products, content, and general payments
 */
contract RelynkProcessor is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;
    using ECDSA for bytes32;
    using MessageHashUtils for bytes32;

    enum LinkType {
        PAYMENT,
        DONATION,
        PRODUCT,
        CONTENT
    }

    enum AmountType {
        FIXED,
        DYNAMIC
    }

    enum UsageType {
        ONE_TIME,   // Link can only be used once
        REUSABLE    // Link can be used multiple times
    }

    struct LinkData {
        string linkId;          // Unique identifier (e.g., "pembayaran-sepatu")
        address creator;        // Creator's wallet address
        LinkType linkType;      // Type of link
        AmountType amountType;  // Fixed or dynamic amount
        UsageType usageType;    // One-time or reusable (only applies to PAYMENT links)
        uint256 amount;         // Required amount (for FIXED) or suggested amount (for DYNAMIC)
        address token;          // Token address (address(0) for ETH)
        uint256 expires;        // Link expiration timestamp
        string metadata;        // IPFS hash or other metadata
        uint256 nonce;          // Unique nonce to prevent replay attacks
    }

    error RelynkProcessor__InvalidSignature();
    error RelynkProcessor__LinkExpired();
    error RelynkProcessor__LinkAlreadyUsed();
    error RelynkProcessor__InvalidAmount();
    error RelynkProcessor__TokenNotSupported();
    error RelynkProcessor__InsufficientPayment();
    error RelynkProcessor__TransferFailed();
    error RelynkProcessor__InvalidCreator();
    error RelynkProcessor__FeeTooHigh();
    error RelynkProcessor__InvalidFeeRecipient();
    error RelynkProcessor__NotDonationLink();
    error RelynkProcessor__NotContentLink();
    error RelynkProcessor__NotProductLink();

    event PaymentProcessed(
        string indexed linkId,
        address indexed payer,
        address indexed creator,
        LinkType linkType,
        uint256 amount,
        address token,
        uint256 timestamp
    );

    event DonationProcessed(
        string indexed linkId,
        address indexed donor,
        address indexed creator,
        uint256 amount,
        uint256 platformFee,
        address token,
        string message,
        uint256 timestamp
    );

    event ContentPurchased(
        string indexed linkId,
        address indexed buyer,
        address indexed creator,
        uint256 amount,
        address token,
        string contentHash,
        uint256 timestamp
    );

    event ProductPurchased(
        string indexed linkId,
        address indexed buyer,
        address indexed creator,
        uint256 amount,
        address token,
        string productData,
        uint256 timestamp
    );

    mapping(address => bool) public supportedTokens;
    mapping(string => bool) public usedLinks; // linkId => used
    mapping(address => uint256) public totalEarnings; // creator => ETH earnings
    mapping(address => mapping(address => uint256)) public tokenEarnings; // creator => token => earnings

    IProfileRegistry public profileRegistry;
    address public feeRecipient;
    uint256 public platformFeePercentage;
    uint256 public constant MAX_PLATFORM_FEE = 500; // 5% max
    uint256 public constant FEE_DENOMINATOR = 10000;

    constructor(
        uint256 _platformFeePercentage,
        address _feeRecipient,
        address[] memory _supportedTokens,
        address _profileRegistry
    ) Ownable(msg.sender) {
        if (_platformFeePercentage > MAX_PLATFORM_FEE) {
            revert RelynkProcessor__FeeTooHigh();
        }
        if (_feeRecipient == address(0)) {
            revert RelynkProcessor__InvalidFeeRecipient();
        }

        platformFeePercentage = _platformFeePercentage;
        feeRecipient = _feeRecipient;
        profileRegistry = IProfileRegistry(_profileRegistry);

        // Add supported tokens
        for (uint i = 0; i < _supportedTokens.length; i++) {
            supportedTokens[_supportedTokens[i]] = true;
        }
    }

    /**
     * @dev Process a general payment using a signed link
     * @param linkData The payment link data
     * @param signature Creator's signature of the link data
     * @param message Optional message from payer
     * @param customAmount Amount for dynamic payments (ignored for fixed payments)
     */
    function processPayment(
        LinkData calldata linkData,
        bytes calldata signature,
        string calldata message,
        uint256 customAmount
    ) external nonReentrant {
        _validateLink(linkData, signature);

        uint256 paymentAmount;
        if (linkData.amountType == AmountType.FIXED) {
            paymentAmount = linkData.amount;
        } else {
            // For dynamic payments, use the custom amount provided by the user
            if (customAmount == 0) revert RelynkProcessor__InvalidAmount();
            paymentAmount = customAmount;
        }

        // Mark link as used only for ONE_TIME payment links
        if (linkData.usageType == UsageType.ONE_TIME) {
            usedLinks[linkData.linkId] = true;
        }

        _processPaymentTransfer(linkData.creator, paymentAmount, linkData.token);

        emit PaymentProcessed(
            linkData.linkId,
            msg.sender,
            linkData.creator,
            linkData.linkType,
            paymentAmount,
            linkData.token,
            block.timestamp
        );
    }

    /**
     * @dev Process a donation using a signed link (includes profile fee handling)
     * @param linkData The donation link data
     * @param signature Creator's signature of the link data
     * @param message Message from donor
     * @param customAmount Amount for donation (donations are always dynamic)
     */
    function processDonation(
        LinkData calldata linkData,
        bytes calldata signature,
        string calldata message,
        uint256 customAmount
    ) external nonReentrant {
        if (linkData.linkType != LinkType.DONATION) revert RelynkProcessor__NotDonationLink();
        _validateLink(linkData, signature);

        // Donations are always dynamic - ignore the amountType and use customAmount
        if (customAmount == 0) revert RelynkProcessor__InvalidAmount();
        uint256 donationAmount = customAmount;

        // Process payment transfer - ProfileRegistry will handle fee deduction at withdrawal
        _processPaymentTransfer(linkData.creator, donationAmount, linkData.token);

        emit DonationProcessed(
            linkData.linkId,
            msg.sender,
            linkData.creator,
            donationAmount,
            0, // No immediate platform fee - deducted at withdrawal
            linkData.token,
            message,
            block.timestamp
        );
    }

    /**
     * @dev Purchase content using a signed link
     * @param linkData The content link data
     * @param signature Creator's signature of the link data
     */
    function purchaseContent(
        LinkData calldata linkData,
        bytes calldata signature
    ) external nonReentrant {
        if (linkData.linkType != LinkType.CONTENT) revert RelynkProcessor__NotContentLink();
        _validateLink(linkData, signature);
        
        uint256 paymentAmount = linkData.amount; // Content always uses fixed amounts
        _processPaymentTransfer(linkData.creator, paymentAmount, linkData.token);

        // Content links are always reusable - multiple users can purchase the same content

        emit ContentPurchased(
            linkData.linkId,
            msg.sender,
            linkData.creator,
            paymentAmount,
            linkData.token,
            linkData.metadata,
            block.timestamp
        );
    }

    /**
     * @dev Purchase product using a signed link
     * @param linkData The product link data
     * @param signature Creator's signature of the link data
     */
    function purchaseProduct(
        LinkData calldata linkData,
        bytes calldata signature
    ) external nonReentrant {
        if (linkData.linkType != LinkType.PRODUCT) revert RelynkProcessor__NotProductLink();
        _validateLink(linkData, signature);
        
        uint256 paymentAmount = linkData.amount; // Products always use fixed amounts
        _processPaymentTransfer(linkData.creator, paymentAmount, linkData.token);

        // Product links are always reusable - multiple users can purchase the same product

        emit ProductPurchased(
            linkData.linkId,
            msg.sender,
            linkData.creator,
            paymentAmount,
            linkData.token,
            linkData.metadata,
            block.timestamp
        );
    }

    /**
     * @dev Validates link signature and expiration
     */
    function _validateLink(LinkData calldata linkData, bytes calldata signature) internal view {
        // Check expiration
        if (block.timestamp > linkData.expires) {
            revert RelynkProcessor__LinkExpired();
        }

        // Check if link is already used (for single-use links)
        if (usedLinks[linkData.linkId]) {
            revert RelynkProcessor__LinkAlreadyUsed();
        }

        // Validate signature
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = linkHash.toEthSignedMessageHash();
        address signer = ethSignedMessageHash.recover(signature);
        
        if (signer != linkData.creator) {
            revert RelynkProcessor__InvalidSignature();
        }
    }

    /**
     * @dev Creates hash of link data for signature verification
     */
    function _hashLinkData(LinkData calldata linkData) internal pure returns (bytes32) {
        return keccak256(abi.encode(
            linkData.linkId,
            linkData.creator,
            linkData.linkType,
            linkData.amountType,
            linkData.usageType,
            linkData.amount,
            linkData.token,
            linkData.expires,
            linkData.metadata,
            linkData.nonce
        ));
    }



    /**
     * @dev Processes payment transfer with proper validations (records earnings for withdrawal)
     */
    function _processPaymentTransfer(address creator, uint256 amount, address token) internal {
        // Validate token is supported
        if (!supportedTokens[token]) revert RelynkProcessor__TokenNotSupported();

        // Transfer tokens from sender to this contract, then approve ProfileRegistry to handle it
        IERC20(token).safeTransferFrom(msg.sender, address(this), amount);
        IERC20(token).approve(address(profileRegistry), amount);
        profileRegistry.recordEarnings(creator, token, amount);
    }



    /**
     * @dev Updates supported tokens (only owner)
     */
    function updateSupportedToken(address token, bool supported) external onlyOwner {
        supportedTokens[token] = supported;
    }

    /**
     * @dev Updates platform fee (only owner)
     */
    function updatePlatformFee(uint256 newFee) external onlyOwner {
        if (newFee > MAX_PLATFORM_FEE) revert RelynkProcessor__FeeTooHigh();
        platformFeePercentage = newFee;
    }

    /**
     * @dev Updates fee recipient (only owner)
     */
    function updateFeeRecipient(address newRecipient) external onlyOwner {
        if (newRecipient == address(0)) revert RelynkProcessor__InvalidFeeRecipient();
        feeRecipient = newRecipient;
    }
}
