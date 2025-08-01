Solidity Coding Pattern Rules for GitHub Copilot
Overview
This document defines coding patterns and rules for Solidity smart contract development to be used with GitHub Copilot. These rules ensure security, gas optimization, readability, and maintainability.
General Principles
1. Security First

Always follow the Checks-Effects-Interactions (CEI) pattern
Use OpenZeppelin contracts for standard implementations
Implement proper access controls using modifiers
Add reentrancy guards where necessary
Validate all inputs and state changes

2. Gas Optimization

Prefer uint256 over smaller uint types unless packing is beneficial
Use calldata for external function parameters that won't be modified
Cache storage variables in memory when used multiple times
Use events for data that doesn't need to be accessed on-chain

3. Code Quality

Follow consistent naming conventions
Write comprehensive NatSpec documentation
Use descriptive variable and function names
Implement proper error handling with custom errors

Naming Conventions
Variables
solidity// State variables - camelCase with descriptive names
uint256 public totalSupply;
mapping(address => uint256) private balances;
address private contractOwner;

// Constants - UPPER_SNAKE_CASE
uint256 public constant MAX_SUPPLY = 1000000;
bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");

// Local variables - camelCase
uint256 amountToTransfer;
address recipientAddress;
Functions
solidity// External/Public functions - camelCase
function transferTokens(address to, uint256 amount) external;
function getBalance(address account) external view returns (uint256);

// Internal/Private functions - underscore prefix
function _beforeTokenTransfer(address from, address to, uint256 amount) internal;
function _validateTransfer(address to, uint256 amount) private view;
Events and Errors
solidity// Events - PascalCase with descriptive names
event TokenTransferred(address indexed from, address indexed to, uint256 amount);
event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

// Custom Errors - PascalCase with Error suffix
error InsufficientBalance(uint256 available, uint256 required);
error UnauthorizedAccess(address caller);
error InvalidAddress();
Contract Structure Template
solidity// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ContractName
 * @dev Brief description of the contract's purpose
 * @author Your Name
 */
contract ContractName is ReentrancyGuard, Ownable {
    // Type declarations
    using SafeMath for uint256;
    
    // State variables
    uint256 public constant MAX_SUPPLY = 1000000;
    uint256 private _totalSupply;
    mapping(address => uint256) private _balances;
    
    // Events
    event BalanceUpdated(address indexed account, uint256 newBalance);
    
    // Errors
    error InsufficientBalance(uint256 available, uint256 required);
    
    // Modifiers
    modifier validAddress(address addr) {
        if (addr == address(0)) revert InvalidAddress();
        _;
    }
    
    // Constructor
    constructor(address initialOwner) {
        _transferOwnership(initialOwner);
    }
    
    // External functions
    // Public functions
    // Internal functions
    // Private functions
}
Security Patterns
1. Checks-Effects-Interactions Pattern
solidityfunction withdraw(uint256 amount) external nonReentrant {
    // Checks
    if (balances[msg.sender] < amount) {
        revert InsufficientBalance(balances[msg.sender], amount);
    }
    
    // Effects
    balances[msg.sender] -= amount;
    
    // Interactions
    (bool success, ) = msg.sender.call{value: amount}("");
    if (!success) revert TransferFailed();
}
2. Access Control Pattern
soliditymodifier onlyAuthorized() {
    if (!hasRole(ADMIN_ROLE, msg.sender)) {
        revert UnauthorizedAccess(msg.sender);
    }
    _;
}

function adminFunction() external onlyAuthorized {
    // Admin-only logic
}
3. Input Validation Pattern
solidityfunction transfer(address to, uint256 amount) external {
    if (to == address(0)) revert InvalidAddress();
    if (amount == 0) revert InvalidAmount();
    if (balances[msg.sender] < amount) {
        revert InsufficientBalance(balances[msg.sender], amount);
    }
    
    // Transfer logic
}
Gas Optimization Patterns
1. Storage Optimization
solidity// Pack structs efficiently
struct User {
    uint128 balance;    // 16 bytes
    uint64 lastUpdate;  // 8 bytes
    bool isActive;      // 1 byte (packed in same slot)
    address wallet;     // 20 bytes (new slot)
}

// Cache storage reads
function expensiveFunction() external {
    uint256 cachedBalance = balances[msg.sender]; // Cache storage read
    
    if (cachedBalance > 1000) {
        // Use cached value instead of reading storage again
        processLargeBalance(cachedBalance);
    }
}
2. Function Parameter Optimization
solidity// Use calldata for external functions
function processData(uint256[] calldata data) external {
    for (uint256 i = 0; i < data.length; i++) {
        // Process data
    }
}

// Use memory for internal functions when data is modified
function _processData(uint256[] memory data) internal {
    data[0] = 100; // Modifying data
}
3. Loop Optimization
solidityfunction batchTransfer(address[] calldata recipients, uint256[] calldata amounts) external {
    uint256 length = recipients.length;
    if (length != amounts.length) revert ArrayLengthMismatch();
    
    for (uint256 i; i < length;) {
        _transfer(msg.sender, recipients[i], amounts[i]);
        unchecked { ++i; }
    }
}
Error Handling Patterns
1. Custom Errors (Gas Efficient)
solidity// Define custom errors
error InsufficientFunds(uint256 available, uint256 required);
error TransferToZeroAddress();
error ExceedsMaxSupply(uint256 requested, uint256 maxSupply);

// Use in functions
function mint(address to, uint256 amount) external {
    if (to == address(0)) revert TransferToZeroAddress();
    if (totalSupply + amount > MAX_SUPPLY) {
        revert ExceedsMaxSupply(amount, MAX_SUPPLY);
    }
    
    _mint(to, amount);
}
2. Safe External Calls
solidityfunction safeExternalCall(address target, bytes calldata data) external returns (bool success) {
    (success, ) = target.call(data);
    if (!success) {
        // Handle failure appropriately
        emit ExternalCallFailed(target);
    }
}
Documentation Standards
1. NatSpec Documentation
solidity/**
 * @title Token Contract
 * @dev Implementation of a basic ERC20 token with additional features
 * @author Your Name
 */
contract Token {
    /**
     * @dev Transfers tokens from sender to recipient
     * @param to The address to transfer tokens to
     * @param amount The amount of tokens to transfer
     * @return success True if transfer was successful
     * @notice This function will revert if sender has insufficient balance
     */
    function transfer(address to, uint256 amount) external returns (bool success) {
        // Implementation
    }
}
2. Code Comments
solidityfunction complexCalculation(uint256 input) internal pure returns (uint256) {
    // Apply compound interest formula: A = P(1 + r)^t
    uint256 rate = 105; // 5% interest (scaled by 100)
    uint256 periods = 12;
    
    // Use safe math to prevent overflow
    uint256 result = input;
    for (uint256 i = 0; i < periods; i++) {
        result = (result * rate) / 100;
    }
    
    return result;
}
Testing Patterns
1. Event Testing
solidityfunction testTransfer() external {
    // Expect specific event emission
    vm.expectEmit(true, true, false, true);
    emit Transfer(alice, bob, 100);
    
    token.transfer(bob, 100);
}
2. Error Testing
solidityfunction testInsufficientBalance() external {
    // Test custom error with parameters
    vm.expectRevert(
        abi.encodeWithSelector(
            Token.InsufficientBalance.selector,
            0,
            100
        )
    );
    
    token.transfer(bob, 100);
}
Common Anti-Patterns to Avoid
1. DON'T Use tx.origin for Authorization
solidity// BAD
if (tx.origin == owner) {
    // This can be exploited
}

// GOOD
if (msg.sender == owner) {
    // Secure authorization
}
2. DON'T Ignore Return Values
solidity// BAD
token.transfer(recipient, amount);

// GOOD
bool success = token.transfer(recipient, amount);
if (!success) revert TransferFailed();