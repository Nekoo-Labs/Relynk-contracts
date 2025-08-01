# Relynk Smart Contract API Reference

## RelynkProcessor Contract

### State Variables

```solidity
mapping(address => bool) public supportedTokens;
mapping(string => bool) public usedLinks;
uint256 public defaultPlatformFeePercent;
address public feeRecipient;
IProfileRegistry public profileRegistry;
```

### Enums

```solidity
enum LinkType {
    PAYMENT,    // 0 - General payments
    DONATION,   // 1 - Charitable donations  
    CONTENT,    // 2 - Digital content purchases
    PRODUCT     // 3 - Physical/digital products
}

enum AmountType {
    FIXED,      // 0 - Fixed amount payments
    DYNAMIC     // 1 - Dynamic amount payments
}

enum UsageType {
    ONE_TIME,   // 0 - Link can only be used once
    REUSABLE    // 1 - Link can be used multiple times
}
```

### Functions

#### processPayment
```solidity
function processPayment(
    LinkData calldata linkData,
    bytes calldata signature,
    string calldata message,
    uint256 customAmount
) external nonReentrant
```

**Description**: Process a general payment using a signed link

**Parameters**:
- `linkData`: The payment link data structure
- `signature`: Creator's cryptographic signature of the link data
- `message`: Optional message from the payer
- `customAmount`: Amount for dynamic payments (ignored for fixed payments)

**Requirements**:
- Link must not be expired
- Signature must be valid
- For ONE_TIME links: Link must not have been used before
- For FIXED amounts: Uses `linkData.amount`
- For DYNAMIC amounts: Uses `customAmount` (must be > 0)
- Token must be supported
- Caller must have sufficient token balance and approval

**Effects**:
- Transfers tokens from caller to ProfileRegistry
- Records earnings for creator
- For ONE_TIME links: Marks link as used
- Emits `PaymentProcessed` event

**Gas Estimate**: ~150,000 - 200,000 gas

#### processDonation
```solidity
function processDonation(
    LinkData calldata linkData,
    bytes calldata signature,
    string calldata message,
    uint256 customAmount
) external nonReentrant
```

**Description**: Process a donation (always uses dynamic amount)

**Parameters**:
- `linkData`: The donation link data structure
- `signature`: Creator's cryptographic signature
- `message`: Message from the donor
- `customAmount`: Donation amount (required, ignores linkData.amount)

**Requirements**:
- `linkData.linkType` must be `DONATION`
- Link must not be expired
- Signature must be valid
- `customAmount` must be > 0
- Token must be supported
- Caller must have sufficient token balance and approval

**Effects**:
- Transfers tokens from caller to ProfileRegistry
- Records earnings for creator
- Emits `DonationProcessed` event

**Note**: Donations are always reusable and always use dynamic amounts

**Gas Estimate**: ~140,000 - 180,000 gas

#### purchaseContent
```solidity
function purchaseContent(
    LinkData calldata linkData,
    bytes calldata signature
) external nonReentrant
```

**Description**: Purchase digital content (always reusable)

**Parameters**:
- `linkData`: The content link data structure
- `signature`: Creator's cryptographic signature

**Requirements**:
- `linkData.linkType` must be `CONTENT`
- Link must not be expired
- Signature must be valid
- Token must be supported
- Caller must have sufficient token balance and approval

**Effects**:
- Transfers tokens from caller to ProfileRegistry
- Records earnings for creator
- Emits `ContentPurchased` event

**Note**: Content links are always reusable (never marked as used)

**Gas Estimate**: ~130,000 - 170,000 gas

#### purchaseProduct
```solidity
function purchaseProduct(
    LinkData calldata linkData,
    bytes calldata signature
) external nonReentrant
```

**Description**: Purchase a product (always reusable)

**Parameters**:
- `linkData`: The product link data structure
- `signature`: Creator's cryptographic signature

**Requirements**:
- `linkData.linkType` must be `PRODUCT`
- Link must not be expired
- Signature must be valid
- Token must be supported
- Caller must have sufficient token balance and approval

**Effects**:
- Transfers tokens from caller to ProfileRegistry
- Records earnings for creator
- Emits `ProductPurchased` event

**Note**: Product links are always reusable (never marked as used)

**Gas Estimate**: ~130,000 - 170,000 gas

### View Functions

#### supportedTokens
```solidity
function supportedTokens(address token) external view returns (bool)
```

**Description**: Check if a token is supported for payments

**Parameters**:
- `token`: Token contract address

**Returns**: `true` if token is supported, `false` otherwise

#### usedLinks
```solidity
function usedLinks(string calldata linkId) external view returns (bool)
```

**Description**: Check if a one-time link has been used

**Parameters**:
- `linkId`: Unique link identifier

**Returns**: `true` if link has been used, `false` otherwise

### Events

#### PaymentProcessed
```solidity
event PaymentProcessed(
    string indexed linkId,
    address indexed payer,
    address indexed creator,
    LinkType linkType,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

#### DonationProcessed
```solidity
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
```

#### ContentPurchased
```solidity
event ContentPurchased(
    string indexed linkId,
    address indexed buyer,
    address indexed creator,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

#### ProductPurchased
```solidity
event ProductPurchased(
    string indexed linkId,
    address indexed buyer,
    address indexed creator,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

## ProfileRegistry Contract

### State Variables

```solidity
mapping(string => Profile) public profiles;
mapping(address => string) public ownerToUsername;
mapping(string => bool) public usernameExists;
mapping(string => ProfileFeeConfig) public profileFeeConfigs;
mapping(address => mapping(address => CreatorEarnings)) public creatorEarnings;
mapping(address => bool) public authorizedProcessors;
mapping(address => bool) public supportedTokens;
uint256 public defaultPlatformFeePercent;
uint256 public totalProfiles;
address public feeRecipient;
```

### Structs

```solidity
struct Profile {
    address owner;
    string ipfsHash;
    uint256 createdAt;
    uint256 updatedAt;
}

struct ProfileFeeConfig {
    bool useCustomFees;
    uint256 platformFeePercent;
}

struct CreatorEarnings {
    uint256 totalEarned;
    uint256 totalWithdrawn;
}
```

### Functions

#### createProfile
```solidity
function createProfile(
    string calldata username,
    string calldata ipfsHash
) external
```

**Description**: Create a new user profile

**Parameters**:
- `username`: Unique username (3-20 characters, alphanumeric + hyphens)
- `ipfsHash`: IPFS hash containing profile metadata

**Requirements**:
- Username must be 3-20 characters
- Username must be alphanumeric with optional hyphens (not at start/end)
- Username must not be taken
- Username must not be reserved
- Caller must not already have a profile

**Effects**:
- Creates new profile
- Maps username to caller address
- Increments total profiles counter
- Emits `ProfileCreated` event

**Gas Estimate**: ~100,000 - 150,000 gas

#### withdrawEarnings
```solidity
function withdrawEarnings(
    address token,
    uint256 amount
) external nonReentrant
```

**Description**: Withdraw earnings with platform fee deduction

**Parameters**:
- `token`: Token contract address to withdraw
- `amount`: Amount to withdraw (before fees)

**Requirements**:
- Caller must have a profile
- Token must be supported
- Amount must not exceed available earnings
- Amount must be > 0

**Effects**:
- Calculates platform fee based on profile settings
- Transfers net amount to creator
- Transfers platform fee to fee recipient
- Updates withdrawal records
- Emits `EarningsWithdrawn` event

**Gas Estimate**: ~80,000 - 120,000 gas

#### recordEarnings
```solidity
function recordEarnings(
    address creator,
    address token,
    uint256 amount
) external
```

**Description**: Record earnings for a creator (called by authorized processors)

**Parameters**:
- `creator`: Creator's address
- `token`: Token contract address
- `amount`: Amount earned

**Requirements**:
- Caller must be authorized processor
- Token must be supported
- Amount must be > 0

**Effects**:
- Transfers tokens from caller to contract
- Updates creator's earnings record

**Access**: Only authorized payment processors

**Gas Estimate**: ~60,000 - 100,000 gas

### View Functions

#### getProfile
```solidity
function getProfile(string calldata username) 
    external view returns (
        address owner,
        string memory ipfsHash,
        uint256 createdAt,
        uint256 updatedAt
    )
```

#### getCreatorEarnings
```solidity
function getCreatorEarnings(address creator, address token)
    external view returns (
        uint256 totalEarned,
        uint256 totalWithdrawn,
        uint256 availableToWithdraw
    )
```

#### isUsernameAvailable
```solidity
function isUsernameAvailable(string calldata username) 
    external view returns (bool)
```

#### calculateProfileFees
```solidity
function calculateProfileFees(string calldata username, uint256 amount)
    external view returns (
        uint256 creatorAmount,
        uint256 platformFeeAmount
    )
```

### Events

#### ProfileCreated
```solidity
event ProfileCreated(
    address indexed owner,
    string indexed username,
    string ipfsHash,
    uint256 timestamp
);
```

#### EarningsWithdrawn
```solidity
event EarningsWithdrawn(
    address indexed creator,
    uint256 totalAmount,
    uint256 creatorAmount,
    uint256 platformFee,
    address token
);
```

## Mock Token Contracts

### MockUSDC
- **Symbol**: USDC
- **Decimals**: 6
- **Initial Supply**: 1,000,000 USDC

### MockUSDT  
- **Symbol**: USDT
- **Decimals**: 6
- **Initial Supply**: 1,000,000 USDT

### MockIDRX
- **Symbol**: IDRX
- **Decimals**: 2
- **Initial Supply**: 1,000,000 IDRX

### Functions
```solidity
function mint(address to, uint256 amount) external
```

**Description**: Mint tokens to an address (for testing)

## Constants and Limits

```solidity
// Platform fee limits
uint256 public constant MIN_PLATFORM_FEE_PERCENT = 100;  // 1%
uint256 public constant MAX_PLATFORM_FEE_PERCENT = 500;  // 5%
uint256 public constant FEE_DENOMINATOR = 10000;         // 100%

// Username limits
uint256 public constant MIN_USERNAME_LENGTH = 3;
uint256 public constant MAX_USERNAME_LENGTH = 20;
```

## Error Reference

### RelynkProcessor Errors
- `RelynkProcessor__InvalidSignature()`
- `RelynkProcessor__LinkExpired()`
- `RelynkProcessor__LinkAlreadyUsed()`
- `RelynkProcessor__InvalidAmount()`
- `RelynkProcessor__TokenNotSupported()`
- `RelynkProcessor__NotPaymentLink()`
- `RelynkProcessor__NotDonationLink()`
- `RelynkProcessor__NotContentLink()`
- `RelynkProcessor__NotProductLink()`

### ProfileRegistry Errors
- `ProfileRegistry__UsernameTooShort()`
- `ProfileRegistry__UsernameTooLong()`
- `ProfileRegistry__UsernameAlreadyTaken()`
- `ProfileRegistry__InvalidUsernameFormat()`
- `ProfileRegistry__NoProfileFound()`
- `ProfileRegistry__InsufficientPlatformFee()`
- `ProfileRegistry__TokenNotSupported()`
- `ProfileRegistry__UnauthorizedProcessor()`
