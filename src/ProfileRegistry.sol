// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title ProfileRegistry
 * @dev Registry contract for Relynk user profiles and username management
 * Handles username registration, profile ownership, and metadata management
 */
contract ProfileRegistry is Ownable, ReentrancyGuard {

    error ProfileRegistry__InsufficientPlatformFee();
    error ProfileRegistry__UsernameTooShort();
    error ProfileRegistry__UsernameTooLong();
    error ProfileRegistry__UsernameAlreadyTaken();
    error ProfileRegistry__AddressAlreadyHasProfile();
    error ProfileRegistry__InvalidUsernameFormat();
    error ProfileRegistry__NoProfileFound();
    error ProfileRegistry__ProfileDoesNotExist();
    error ProfileRegistry__InvalidNewOwner();
    error ProfileRegistry__NoFeesToWithdraw();
    error ProfileRegistry__TransferFailed();
    error ProfileRegistry__InvalidFeeConfig();
    error ProfileRegistry__FeeTooHigh();
    error ProfileRegistry__UsernameReserved();
    error ProfileRegistry__UnauthorizedProcessor();
    error ProfileRegistry__TokenNotSupported();

    event ProfileCreated(
        address indexed owner,
        string indexed username,
        string ipfsHash,
        uint256 timestamp
    );
    
    event ProfileUpdated(
        address indexed owner,
        string indexed username,
        string newIpfsHash,
        uint256 timestamp
    );
    
    event ProfileFeeConfigUpdated(
        address indexed owner,
        string indexed username,
        bool useCustomFees,
        uint256 platformFeePercent
    );
    
    event EarningsWithdrawn(
        address indexed creator,
        uint256 totalAmount,
        uint256 creatorAmount,
        uint256 platformFeeAmount,
        address indexed token
    );
    
    event PlatformFeeUpdated(uint256 oldFee, uint256 newFee);
    
    struct Profile {
        address owner;
        string ipfsHash; // Contains bio, social links, profile picture
        uint256 createdAt;
        uint256 updatedAt;
    }
    
    struct ProfileFeeConfig {
        bool useCustomFees;          // Whether to use custom fees or platform defaults
        uint256 platformFeePercent; // (100-500 basis points = 1-5%)
    }
    
    struct CreatorEarnings {
        uint256 totalEarned;
        uint256 totalWithdrawn;
    }

    mapping(string => Profile) public profiles;
    mapping(address => string) public ownerToUsername;
    mapping(string => bool) public usernameExists;
    mapping(string => ProfileFeeConfig) public profileFeeConfigs;
    mapping(address => mapping(address => CreatorEarnings)) public creatorEarnings; // creator => token => earnings
    mapping(address => bool) public authorizedProcessors;
    mapping(address => bool) public supportedTokens;

    uint256 public defaultPlatformFeePercent;
    uint256 public totalProfiles;
    address public feeRecipient;
    
    uint256 public constant MAX_USERNAME_LENGTH = 32;
    uint256 public constant MIN_USERNAME_LENGTH = 3;
    uint256 public constant MIN_PLATFORM_FEE_PERCENT = 100; // 1% min
    uint256 public constant MAX_PLATFORM_FEE_PERCENT = 500; // 5% max
    uint256 public constant FEE_DENOMINATOR = 10000;
    
    constructor(
        uint256 _defaultPlatformFeePercent,
        address _feeRecipient,
        address[] memory _supportedTokens
    ) Ownable(msg.sender) {
        if (_defaultPlatformFeePercent < MIN_PLATFORM_FEE_PERCENT ||
            _defaultPlatformFeePercent > MAX_PLATFORM_FEE_PERCENT) {
            revert ProfileRegistry__InvalidFeeConfig();
        }
        defaultPlatformFeePercent = _defaultPlatformFeePercent;
        feeRecipient = _feeRecipient;

        for (uint i = 0; i < _supportedTokens.length; i++) {
            supportedTokens[_supportedTokens[i]] = true;
        }
    }
    
    /**
     * @dev Creates a new profile with username
     * @param username The desired username (must be unique)
     * @param ipfsHash IPFS hash containing profile metadata
     */
    function createProfile(
        string calldata username,
        string calldata ipfsHash
    ) external nonReentrant {
        if (bytes(username).length < MIN_USERNAME_LENGTH) revert ProfileRegistry__UsernameTooShort();
        if (bytes(username).length > MAX_USERNAME_LENGTH) revert ProfileRegistry__UsernameTooLong();
        if (usernameExists[username]) revert ProfileRegistry__UsernameAlreadyTaken();
        if (bytes(ownerToUsername[msg.sender]).length != 0) revert ProfileRegistry__AddressAlreadyHasProfile();
        if (!_isValidUsername(username)) revert ProfileRegistry__InvalidUsernameFormat();
        
        profiles[username] = Profile({
            owner: msg.sender,
            ipfsHash: ipfsHash,
            createdAt: block.timestamp,
            updatedAt: block.timestamp
        });
        
        usernameExists[username] = true;
        ownerToUsername[msg.sender] = username;
        totalProfiles++;
        
        emit ProfileCreated(msg.sender, username, ipfsHash, block.timestamp);
    }
    
    /**
     * @dev Updates profile metadata
     * @param newIpfsHash New IPFS hash containing updated profile metadata
     */
    function updateProfile(string calldata newIpfsHash) external {
        string memory username = ownerToUsername[msg.sender];
        if (bytes(username).length == 0) revert ProfileRegistry__NoProfileFound();
        
        profiles[username].ipfsHash = newIpfsHash;
        profiles[username].updatedAt = block.timestamp;
        
        emit ProfileUpdated(msg.sender, username, newIpfsHash, block.timestamp);
    }
    
    /**
     * @dev Gets profile by username
     */
    function getProfile(string calldata username) external view returns (Profile memory) {
        if (!usernameExists[username]) revert ProfileRegistry__ProfileDoesNotExist();
        return profiles[username];
    }
    
    /**
     * @dev Gets profile by owner address
     */
    function getProfileByOwner(address owner) external view returns (Profile memory, string memory) {
        string memory username = ownerToUsername[owner];
        if (bytes(username).length == 0) revert ProfileRegistry__NoProfileFound();
        return (profiles[username], username);
    }
    
    /**
     * @dev Checks if username is available
     */
    function isUsernameAvailable(string calldata username) external view returns (bool) {
        return !usernameExists[username] && _isValidUsername(username);
    }
    
    /**
     * @dev Validates username format with enhanced security
     * Only allows alphanumeric characters and hyphens, no consecutive hyphens
     * Prevents reserved words and potentially malicious patterns
     */
    function _isValidUsername(string calldata username) internal pure returns (bool) {
        bytes memory usernameBytes = bytes(username);
        uint256 length = usernameBytes.length;
        
        // Early return for empty username
        if (length == 0) return false;
        
        // Check first and last character (cannot be hyphen or underscore)
        bytes1 firstChar = usernameBytes[0];
        bytes1 lastChar = usernameBytes[length - 1];
        if (firstChar == 0x2D || firstChar == 0x5F || lastChar == 0x2D || lastChar == 0x5F) {
            return false;
        }
        
        // Check for reserved words (case-insensitive)
        if (_isReservedWord(username)) {
            return false;
        }
        
        bool previousWasHyphen = false;
        uint256 consecutiveNumbers = 0;
        
        for (uint256 i = 0; i < length; i++) {
            bytes1 char = usernameBytes[i];
            
            // Check for valid characters (a-z, A-Z, 0-9, -)
            bool isLowercase = (char >= 0x61 && char <= 0x7A); // a-z
            bool isUppercase = (char >= 0x41 && char <= 0x5A); // A-Z
            bool isNumeric = (char >= 0x30 && char <= 0x39);   // 0-9
            bool isHyphen = char == 0x2D;                      // -
            
            if (!isLowercase && !isUppercase && !isNumeric && !isHyphen) {
                return false;
            }
            
            // Check for consecutive hyphens
            if (isHyphen && previousWasHyphen) {
                return false;
            }
            
            // Track consecutive numbers (prevent all-numeric after first char)
            if (isNumeric) {
                consecutiveNumbers++;
                if (i > 0 && consecutiveNumbers == length - 1) {
                    return false; // Username cannot be mostly numbers
                }
            } else {
                consecutiveNumbers = 0;
            }
            
            previousWasHyphen = isHyphen;
        }
        
        return true;
    }
    
    /**
     * @dev Checks if username is a reserved word
     */
    function _isReservedWord(string calldata username) internal pure returns (bool) {
        // Convert to lowercase for comparison
        bytes memory lowerUsername = _toLowercase(bytes(username));
        
        // Reserved words that should not be allowed
        bytes32[] memory reserved = new bytes32[](20);
        reserved[0] = keccak256("admin");
        reserved[1] = keccak256("root");
        reserved[2] = keccak256("api");
        reserved[3] = keccak256("www");
        reserved[4] = keccak256("app");
        reserved[5] = keccak256("null");
        reserved[6] = keccak256("undefined");
        reserved[7] = keccak256("system");
        reserved[8] = keccak256("support");
        reserved[9] = keccak256("help");
        reserved[10] = keccak256("about");
        reserved[11] = keccak256("contact");
        reserved[12] = keccak256("terms");
        reserved[13] = keccak256("privacy");
        reserved[14] = keccak256("security");
        reserved[15] = keccak256("official");
        reserved[16] = keccak256("verified");
        reserved[17] = keccak256("test");
        reserved[18] = keccak256("demo");
        
        bytes32 usernameHash = keccak256(lowerUsername);
        
        for (uint256 i = 0; i < reserved.length; i++) {
            if (usernameHash == reserved[i]) {
                return true;
            }
        }
        
        return false;
    }
    
    /**
     * @dev Converts bytes to lowercase
     */
    function _toLowercase(bytes memory data) internal pure returns (bytes memory) {
        for (uint256 i = 0; i < data.length; i++) {
            bytes1 char = data[i];
            if (char >= 0x41 && char <= 0x5A) { // A-Z
                data[i] = bytes1(uint8(char) + 32); // Convert to lowercase
            }
        }
        return data;
    }
    
    // PROFILE FEE CONFIGURATION
    
    /**
     * @dev Sets custom platform fee configuration for caller's profile
     * @param useCustomFees Whether to use custom platform fee or default
     * @param platformFeePercent Platform fee percentage (100-500 basis points = 1-5%)
     */
    function setProfileFeeConfig(
        bool useCustomFees,
        uint256 platformFeePercent
    ) external {
        string memory username = ownerToUsername[msg.sender];
        if (bytes(username).length == 0) revert ProfileRegistry__NoProfileFound();
        if (platformFeePercent < MIN_PLATFORM_FEE_PERCENT || platformFeePercent > MAX_PLATFORM_FEE_PERCENT) {
            revert ProfileRegistry__FeeTooHigh();
        }
        
        ProfileFeeConfig storage config = profileFeeConfigs[username];
        config.useCustomFees = useCustomFees;
        config.platformFeePercent = platformFeePercent;
        
        emit ProfileFeeConfigUpdated(
            msg.sender,
            username,
            useCustomFees,
            platformFeePercent
        );
    }
    
    /**
     * @dev Gets fee configuration for a profile
     * @param username The username to get fee config for
     * @return config The profile fee configuration
     */
    function getProfileFeeConfig(string calldata username) 
        external 
        view 
        returns (ProfileFeeConfig memory config) 
    {
        if (!usernameExists[username]) revert ProfileRegistry__ProfileDoesNotExist();
        return profileFeeConfigs[username];
    }
    
    /**
     * @dev Records earnings for a creator when they receive payments/donations/sales
     * @param creator The creator who earned the money
     * @param token The token address that was earned
     * @param amount Amount of tokens earned
     */
    function recordEarnings(address creator, address token, uint256 amount) external {
        if (!authorizedProcessors[msg.sender]) revert ProfileRegistry__UnauthorizedProcessor();
        if (!supportedTokens[token]) revert ProfileRegistry__TokenNotSupported();

        IERC20(token).transferFrom(msg.sender, address(this), amount);

        creatorEarnings[creator][token].totalEarned += amount;
    }
    
    /**
     * @dev Allows creators to withdraw their earnings (with platform fee deduction)
     * @param token The token address to withdraw
     * @param amount Amount of tokens to withdraw
     */
    function withdrawEarnings(address token, uint256 amount) external nonReentrant {
        address creator = msg.sender;
        string memory username = ownerToUsername[creator];
        if (bytes(username).length == 0) revert ProfileRegistry__NoProfileFound();

        if (!supportedTokens[token]) revert ProfileRegistry__TokenNotSupported();

        uint256 availableAmount = creatorEarnings[creator][token].totalEarned -
                                creatorEarnings[creator][token].totalWithdrawn;

        if (amount > availableAmount) revert ProfileRegistry__InsufficientPlatformFee();

        // Calculate platform fee on withdrawal
        ProfileFeeConfig memory config = profileFeeConfigs[username];
        uint256 feePercent = config.useCustomFees ? config.platformFeePercent : defaultPlatformFeePercent;

        uint256 platformFeeAmount = (amount * feePercent) / FEE_DENOMINATOR;
        uint256 creatorAmount = amount - platformFeeAmount;

        // Update withdrawal records
        creatorEarnings[creator][token].totalWithdrawn += amount;

        // Transfer tokens to creator
        IERC20(token).transfer(creator, creatorAmount);

        // Transfer platform fee to fee recipient
        if (platformFeeAmount > 0) {
            IERC20(token).transfer(feeRecipient, platformFeeAmount);
        }

        emit EarningsWithdrawn(creator, amount, creatorAmount, platformFeeAmount, token);
    }
    
    /**
     * @dev Get creator's earnings information for a specific token
     * @param creator The creator's address
     * @param token The token address to check earnings for
     * @return totalEarned Total amount earned in this token
     * @return totalWithdrawn Total amount withdrawn in this token
     * @return availableToWithdraw Amount available for withdrawal in this token
     */
    function getCreatorEarnings(address creator, address token)
        external view returns (uint256 totalEarned, uint256 totalWithdrawn, uint256 availableToWithdraw) {

        totalEarned = creatorEarnings[creator][token].totalEarned;
        totalWithdrawn = creatorEarnings[creator][token].totalWithdrawn;
        availableToWithdraw = totalEarned - totalWithdrawn;
    }
    
    /**
     * @dev Updates the default platform fee percentage (only owner)
     * @param newFeePercent New fee percentage in basis points (100-500 = 1-5%)
     */
    function updateDefaultPlatformFeePercent(uint256 newFeePercent) external onlyOwner {
        if (newFeePercent < MIN_PLATFORM_FEE_PERCENT || newFeePercent > MAX_PLATFORM_FEE_PERCENT) {
            revert ProfileRegistry__InvalidFeeConfig();
        }
        uint256 oldFee = defaultPlatformFeePercent;
        defaultPlatformFeePercent = newFeePercent;
        emit PlatformFeeUpdated(oldFee, newFeePercent);
    }
    
    /**
     * @dev Updates the fee recipient address (only owner)
     * @param newFeeRecipient New fee recipient address
     */
    function updateFeeRecipient(address newFeeRecipient) external onlyOwner {
        feeRecipient = newFeeRecipient;
    }

    /**
     * @dev Authorizes a payment processor to record earnings (only owner)
     * @param processor Address of the payment processor contract
     * @param authorized Whether the processor is authorized
     */
    function setAuthorizedProcessor(address processor, bool authorized) external onlyOwner {
        authorizedProcessors[processor] = authorized;
    }

    /**
     * @dev Updates supported token status (only owner)
     * @param token Token address to update
     * @param supported Whether the token is supported
     */
    function setSupportedToken(address token, bool supported) external onlyOwner {
        supportedTokens[token] = supported;
    }

    /**
     * @dev Calculates platform fee for a payment to a profile
     * @param username The recipient's username
     * @param amount The payment amount
     * @return creatorAmount Amount going to creator
     * @return platformFeeAmount Amount going to platform  
     */
    function calculateProfileFees(
        string calldata username,
        uint256 amount
    ) external view returns (
        uint256 creatorAmount,
        uint256 platformFeeAmount
    ) {
        if (!usernameExists[username]) revert ProfileRegistry__ProfileDoesNotExist();
        
        ProfileFeeConfig memory config = profileFeeConfigs[username];
        
        if (!config.useCustomFees) {
            // Use default: no platform fee for creator payments
            platformFeeAmount = 0;
            creatorAmount = amount;
            return (creatorAmount, platformFeeAmount);
        }
        
        // Calculate platform fee using custom percentage (1-5%)
        platformFeeAmount = (amount * config.platformFeePercent) / FEE_DENOMINATOR;
        creatorAmount = amount - platformFeeAmount;
        
        return (creatorAmount, platformFeeAmount);
    }
}
