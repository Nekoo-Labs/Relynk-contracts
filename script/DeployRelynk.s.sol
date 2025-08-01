// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";

import {ProfileRegistry} from "../src/ProfileRegistry.sol";
import {MockUSDC, MockUSDT, MockIDRX} from "../src/MockTokens.sol";
import {RelynkProcessor} from "../src/RelynkProcessor.sol";

/**
 * @title DeployRelynk
 * @dev Deployment script for Relynk contracts (ProfileRegistry + RelynkProcessor)
 */
contract DeployRelynk is Script {
    // Deployment parameters
    uint256 public constant DEFAULT_PLATFORM_FEE_PERCENT = 250; // 2.5% fee on withdrawals
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deploying Relynk contracts...");
        console.log("Deployer:", deployer);
        console.log("Deployer balance:", deployer.balance);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy Mock Tokens (Multi-token system)
        console.log("\n=== Deploying Mock Tokens ===");
        MockUSDC mockUSDC = new MockUSDC();
        MockUSDT mockUSDT = new MockUSDT();
        MockIDRX mockIDRX = new MockIDRX();

        console.log("MockUSDC deployed to:", address(mockUSDC));
        console.log("MockUSDT deployed to:", address(mockUSDT));
        console.log("MockIDRX deployed to:", address(mockIDRX));

        // 2. Prepare supported tokens array (Multi-token system)
        address[] memory supportedTokens = new address[](3);
        supportedTokens[0] = address(mockUSDC);
        supportedTokens[1] = address(mockUSDT);
        supportedTokens[2] = address(mockIDRX);

        // 3. Deploy ProfileRegistry with withdrawal-based fees
        console.log("\n=== Deploying ProfileRegistry ===");
        address feeRecipient = deployer; // For demo, use deployer as fee recipient
        ProfileRegistry profileRegistry = new ProfileRegistry(
            DEFAULT_PLATFORM_FEE_PERCENT,
            feeRecipient,
            supportedTokens
        );
        console.log("ProfileRegistry deployed to:", address(profileRegistry));

        // 4. Deploy RelynkProcessor (main payment processor)
        console.log("\n=== Deploying RelynkProcessor ===");
        RelynkProcessor relynkProcessor = new RelynkProcessor(
            DEFAULT_PLATFORM_FEE_PERCENT, // Default fee (not used with withdrawal system)
            feeRecipient,
            supportedTokens,
            address(profileRegistry)
        );
        console.log("RelynkProcessor deployed to:", address(relynkProcessor));

        // 5. Authorize RelynkProcessor to record earnings in ProfileRegistry
        console.log("\n=== Authorizing RelynkProcessor ===");
        profileRegistry.setAuthorizedProcessor(address(relynkProcessor), true);
        console.log("RelynkProcessor authorized to record earnings");

        vm.stopBroadcast();

        // Print deployment summary
        console.log("\n=== Deployment Summary ===");
        console.log("ProfileRegistry:", address(profileRegistry));
        console.log("RelynkProcessor:", address(relynkProcessor));
        console.log("MockUSDC:", address(mockUSDC));
        console.log("MockUSDT:", address(mockUSDT));
        console.log("MockIDRX:", address(mockIDRX));
        console.log("Fee Recipient:", feeRecipient);
        console.log("Default Platform Fee:", DEFAULT_PLATFORM_FEE_PERCENT, "basis points (2.5%)");
        console.log("Supported Tokens:", supportedTokens.length);

        // Print token balances
        console.log("\n=== Initial Token Balances ===");
        console.log("Deployer USDC balance:", mockUSDC.balanceOf(deployer));
        console.log("Deployer USDT balance:", mockUSDT.balanceOf(deployer));
        console.log("Deployer IDRX balance:", mockIDRX.balanceOf(deployer));

        console.log("\n=== Supported Tokens ===");
        console.log("USDC:", address(mockUSDC));
        console.log("USDT:", address(mockUSDT));
        console.log("IDRX:", address(mockIDRX));

        console.log("\n=== Next Steps ===");
        console.log("1. Users can create profiles via ProfileRegistry.createProfile()");
        console.log("2. Users can set custom platform fees (1-5%) via ProfileRegistry.setProfileFeeConfig()");
        console.log("3. Create payment links off-chain and process via RelynkProcessor");
        console.log("4. Users withdraw earnings via ProfileRegistry.withdrawEarnings(token, amount)");
        console.log("5. Supported tokens: USDC, USDT, IDRX");
    }
}
