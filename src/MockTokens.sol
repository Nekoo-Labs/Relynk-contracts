// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MockUSDC
 * @dev Mock USDC token for testing Relynk payments
 */
contract MockUSDC is ERC20, Ownable {
    uint8 private _decimals;
    
    constructor() ERC20("Mock USD Coin", "USDC") Ownable(msg.sender) {
        _decimals = 6; // USDC has 6 decimals
        // Mint initial supply to deployer for testing
        _mint(msg.sender, 1_000_000 * 10**_decimals); // 1M USDC
    }
    
    function decimals() public view virtual override returns (uint8) {
        return _decimals;
    }
    
    /**
     * @dev Mint tokens for testing purposes
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
    
    /**
     * @dev Faucet function for testing - anyone can mint up to 1000 USDC
     */
    function faucet() external {
        uint256 faucetAmount = 1_000 * 10**_decimals; // 1000 USDC
        _mint(msg.sender, faucetAmount);
    }
}
contract MockUSDT is ERC20, Ownable {
    uint8 private _decimals;
    
    constructor() ERC20("Mock USD Tether", "USDT") Ownable(msg.sender) {
        _decimals = 6; // USDT has 6 decimals
        // Mint initial supply to deployer for testing
        _mint(msg.sender, 1_000_000 * 10**_decimals); // 1M USDT
    }
    
    function decimals() public view virtual override returns (uint8) {
        return _decimals;
    }
    
    /**
     * @dev Mint tokens for testing purposes
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
    
    /**
     * @dev Faucet function for testing - anyone can mint up to 1000 USDT
     */
    function faucet() external {
        uint256 faucetAmount = 1_000 * 10**_decimals; // 1000 USDT
        _mint(msg.sender, faucetAmount);
    }
}

/**
 * @title MockIDRX
 * @dev Mock IDRX token for testing Relynk payments
 */
contract MockIDRX is ERC20, Ownable {
    uint8 private _decimals;
    
    constructor() ERC20("Mock Indonesian Rupiah Token", "IDRX") Ownable(msg.sender) {
        _decimals = 2; // IDRX has 2 decimals
        // Mint initial supply to deployer for testing
        _mint(msg.sender, 1_000_000_000 * 10**_decimals); // 1B IDRX
    }
    
    function decimals() public view virtual override returns (uint8) {
        return _decimals;
    }
    
    /**
     * @dev Mint tokens for testing purposes
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
    
    /**
     * @dev Faucet function for testing - anyone can mint up to 100,000 IDRX
     */
    function faucet() external {
        uint256 faucetAmount = 100_000 * 10**_decimals; // 100,000 IDRX
        _mint(msg.sender, faucetAmount);
    }
}
