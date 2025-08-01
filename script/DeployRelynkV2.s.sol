// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ProfileRegistry} from "../src/ProfileRegistry.sol";
import {RelynkProcessor} from "../src/RelynkProcessor.sol";
import {MockUSDC, MockIDRX} from "../src/MockTokens.sol";

contract DeployRelynkV2 is Script {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer:", deployer);
        console.log("Deployer balance:", deployer.balance);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy mock tokens for testing first
        MockUSDC usdc = new MockUSDC();
        MockIDRX idrx = new MockIDRX();
        console.log("MockUSDC deployed at:", address(usdc));
        console.log("MockIDRX deployed at:", address(idrx));
        
        // Set up supported tokens
        address[] memory supportedTokens = new address[](2);
        supportedTokens[0] = address(usdc);
        supportedTokens[1] = address(idrx);

        // Deploy ProfileRegistry with withdrawal-based fees
        uint256 defaultPlatformFeePercent = 250; // 2.5% fee on withdrawals
        address feeRecipient = deployer; // For demo, use deployer as fee recipient
        ProfileRegistry profileRegistry = new ProfileRegistry(defaultPlatformFeePercent, feeRecipient, supportedTokens);
        console.log("ProfileRegistry deployed at:", address(profileRegistry));
        
        // Deploy RelynkProcessor
        uint256 platformFeePercentage = 250; // 2.5%
        // feeRecipient already defined above
        
        RelynkProcessor relynkProcessor = new RelynkProcessor(
            platformFeePercentage,
            feeRecipient,
            supportedTokens,
            address(profileRegistry)
        );
        console.log("RelynkProcessor deployed at:", address(relynkProcessor));
        
        // Mint some test tokens for demo
        usdc.mint(deployer, 1000000 * 10**6); // 1M USDC
        idrx.mint(deployer, 1000000 * 10**18); // 1M IDRX
        
        console.log("=== Deployment Summary ===");
        console.log("ProfileRegistry:", address(profileRegistry));
        console.log("RelynkProcessor:", address(relynkProcessor));
        console.log("MockUSDC:", address(usdc));
        console.log("MockIDRX:", address(idrx));
        console.log("Platform Fee:", platformFeePercentage, "basis points");
        console.log("Fee Recipient:", feeRecipient);
        
        vm.stopBroadcast();
    }
}
