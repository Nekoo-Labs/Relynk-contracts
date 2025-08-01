// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {RelynkProcessor} from "../src/RelynkProcessor.sol";
import {ProfileRegistry} from "../src/ProfileRegistry.sol";
import {MockUSDC} from "../src/MockTokens.sol";

contract RelynkProcessorTest is Test {
    RelynkProcessor public processor;
    ProfileRegistry public profileRegistry;
    MockUSDC public usdc;
    
    address public owner = makeAddr("owner");
    address public creator = makeAddr("creator");
    address public buyer = makeAddr("buyer");
    address public feeRecipient = makeAddr("feeRecipient");
    
    uint256 public creatorPrivateKey = 0x1234567890123456789012345678901234567890123456789012345678901234;
    uint256 public buyerPrivateKey = 0x9876543210987654321098765432109876543210987654321098765432109876;
    
    string constant CREATOR_USERNAME = "testcreator";
    uint256 constant PLATFORM_FEE = 0.01 ether;
    uint256 constant DEFAULT_PLATFORM_FEE_PERCENT = 250; // 2.5%
    
    function setUp() public {
        // Set up accounts with known private keys
        creator = vm.addr(creatorPrivateKey);
        buyer = vm.addr(buyerPrivateKey);
        
        // Deploy contracts with the test contract as owner
        usdc = new MockUSDC();

        address[] memory supportedTokens = new address[](1);
        supportedTokens[0] = address(usdc);

        profileRegistry = new ProfileRegistry(DEFAULT_PLATFORM_FEE_PERCENT, feeRecipient, supportedTokens);
        
        processor = new RelynkProcessor(
            DEFAULT_PLATFORM_FEE_PERCENT,
            feeRecipient,
            supportedTokens,
            address(profileRegistry)
        );

        // Authorize the processor to record earnings
        profileRegistry.setAuthorizedProcessor(address(processor), true);

        // Create profile for creator (FREE - no payment needed)
        vm.deal(creator, 10 ether);
        vm.prank(creator);
        profileRegistry.createProfile(
            CREATOR_USERNAME,
            "QmTestHash"
        );
        
        // Give users some funds for testing
        vm.deal(buyer, 10 ether);
        usdc.mint(buyer, 1000 * 10**6); // 1000 USDC
        
        // Approve tokens
        vm.prank(buyer);
        usdc.approve(address(processor), type(uint256).max);
    }
    
    function testProcessFixedPayment() public {
        // Create link data (this would be done off-chain)
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "pembayaran-sepatu",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.ONE_TIME,
            amount: 100 * 10**6, // 100 USDC
            token: address(usdc), // USDC
            expires: block.timestamp + 1 hours,
            metadata: "QmShoePaymentHash",
            nonce: 12345
        });
        
        // Creator signs the link data (this would be done off-chain)
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(creatorPrivateKey, ethSignedMessageHash);
        bytes memory signature = abi.encodePacked(r, s, v);
        
        uint256 creatorBalanceBefore = usdc.balanceOf(creator);
        
        // Buyer processes payment
        vm.prank(buyer);
        processor.processPayment(linkData, signature, "Payment for shoes", 0);
        
        // Verify payment was recorded as earnings
        (uint256 totalEarned, , uint256 availableToWithdraw) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarned, 100 * 10**6);
        assertEq(availableToWithdraw, 100 * 10**6);
        
        // Creator withdraws earnings
        vm.prank(creator);
        profileRegistry.withdrawEarnings(address(usdc), 100 * 10**6);
        
        // Verify balance increased after withdrawal (minus platform fee)
        uint256 platformFee = (100 * 10**6 * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = 100 * 10**6 - platformFee;
        assertEq(usdc.balanceOf(creator), creatorBalanceBefore + expectedCreatorAmount);
        assertTrue(processor.usedLinks("pembayaran-sepatu"));
    }
    
    function testProcessDynamicDonation() public {
        // First set custom profile fees for the creator to use default platform fees
        vm.prank(creator);
        profileRegistry.setProfileFeeConfig(true, DEFAULT_PLATFORM_FEE_PERCENT);
        
        // Create donation link data
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "donate-to-creator",
            creator: creator,
            linkType: RelynkProcessor.LinkType.DONATION,
            amountType: RelynkProcessor.AmountType.DYNAMIC,
            usageType: RelynkProcessor.UsageType.REUSABLE,
            amount: 10 * 10**6, // 10 USDC suggested amount
            token: address(usdc), // USDC
            expires: block.timestamp + 1 days,
            metadata: "QmDonationHash",
            nonce: 54321
        });
        
        // Creator signs the link data
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(creatorPrivateKey, ethSignedMessageHash);
        bytes memory signature = abi.encodePacked(r, s, v);
        
        uint256 creatorBalanceBefore = usdc.balanceOf(creator);
        uint256 feeRecipientBalanceBefore = usdc.balanceOf(feeRecipient);
        uint256 donationAmount = 50 * 10**6; // 50 USDC - Buyer chooses their own amount
        
        // Calculate expected fees (custom profile fees set)
        uint256 expectedPlatformFee = (donationAmount * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = donationAmount - expectedPlatformFee;
        
        // Buyer processes donation
        vm.prank(buyer);
        processor.processDonation(linkData, signature, "Thanks for your work!", donationAmount);
        
        // Verify donation was recorded as earnings
        (uint256 totalEarned, , uint256 availableToWithdraw) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarned, donationAmount);
        assertEq(availableToWithdraw, donationAmount);
        
        // Creator withdraws earnings
        vm.prank(creator);
        profileRegistry.withdrawEarnings(address(usdc), donationAmount);
        
        // Verify withdrawal processed with platform fee deducted
        assertEq(usdc.balanceOf(creator), creatorBalanceBefore + expectedCreatorAmount);
        // Note: feeRecipient balance will increase when creator withdraws (not during donation)
        assertEq(usdc.balanceOf(feeRecipient), feeRecipientBalanceBefore + expectedPlatformFee);
        
        // Dynamic links should not be marked as used
        assertFalse(processor.usedLinks("donate-to-creator"));
    }
    
    function testProcessContentPurchase() public {
        // Create content link data
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "premium-content-123",
            creator: creator,
            linkType: RelynkProcessor.LinkType.CONTENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.REUSABLE,
            amount: 5 * 10**6, // 5 USDC
            token: address(usdc), // USDC
            expires: block.timestamp + 1 weeks,
            metadata: "QmPremiumContentHash",
            nonce: 98765
        });
        
        // Creator signs the link data
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(creatorPrivateKey, ethSignedMessageHash);
        bytes memory signature = abi.encodePacked(r, s, v);
        
        uint256 creatorBalanceBefore = usdc.balanceOf(creator);
        
        // Buyer purchases content
        vm.prank(buyer);
        processor.purchaseContent(linkData, signature);
        
        // Verify content purchase was recorded as earnings
        (uint256 totalEarned, , uint256 availableToWithdraw) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarned, 5 * 10**6);
        assertEq(availableToWithdraw, 5 * 10**6);
        
        // Creator withdraws earnings
        vm.prank(creator);
        profileRegistry.withdrawEarnings(address(usdc), 5 * 10**6);
        
        // Verify balance increased after withdrawal (minus platform fee)
        uint256 platformFee = (5 * 10**6 * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = 5 * 10**6 - platformFee;
        assertEq(usdc.balanceOf(creator), creatorBalanceBefore + expectedCreatorAmount);

        // Content links are always reusable - should NOT be marked as used
        assertFalse(processor.usedLinks("premium-content-123"));

        // Try to purchase again (should succeed since content is reusable)
        vm.prank(buyer);
        processor.purchaseContent(linkData, signature);

        // Verify creator received payment for second purchase
        // Note: Creator already withdrew 5 USDC, so total earned is 10 USDC but available is only 5 USDC
        (uint256 totalEarnedAfterSecond, uint256 totalWithdrawnAfterSecond, uint256 availableAfterSecond) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarnedAfterSecond, 10 * 10**6); // Two purchases of 5 USDC each
        assertEq(totalWithdrawnAfterSecond, 5 * 10**6); // Already withdrew first purchase
        assertEq(availableAfterSecond, 5 * 10**6); // Only second purchase available
    }
    
    function testProcessProductPurchaseWithUSDC() public {
        // Create product link data for USDC payment
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "digital-product-abc",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PRODUCT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.REUSABLE,
            amount: 50 * 10**6, // 50 USDC
            token: address(usdc),
            expires: block.timestamp + 30 days,
            metadata: "QmDigitalProductHash",
            nonce: 11111
        });
        
        // Creator signs the link data
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(creatorPrivateKey, ethSignedMessageHash);
        bytes memory signature = abi.encodePacked(r, s, v);
        
        uint256 creatorBalanceBefore = usdc.balanceOf(creator);
        
        // Buyer purchases product
        vm.prank(buyer);
        processor.purchaseProduct(linkData, signature);
        
        // Verify product purchase was recorded as earnings
        (uint256 totalEarned, , uint256 availableToWithdraw) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarned, 50 * 10**6);
        assertEq(availableToWithdraw, 50 * 10**6);
        
        // Creator withdraws USDC earnings
        vm.prank(creator);
        profileRegistry.withdrawEarnings(address(usdc), 50 * 10**6);
        
        // Verify balance increased after withdrawal (minus platform fee)
        uint256 platformFee = (50 * 10**6 * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = 50 * 10**6 - platformFee;
        assertEq(usdc.balanceOf(creator), creatorBalanceBefore + expectedCreatorAmount);
        
        // Products can be purchased multiple times
        assertFalse(processor.usedLinks("digital-product-abc"));
        
        // Another buyer can purchase the same product
        address buyer2 = makeAddr("buyer2");
        usdc.mint(buyer2, 1000 * 10**6);
        vm.prank(buyer2);
        usdc.approve(address(processor), type(uint256).max);
        
        vm.prank(buyer2);
        processor.purchaseProduct(linkData, signature);
        
        // Verify second purchase was recorded as earnings (withdrawal-based system)
        (uint256 totalEarned2, uint256 totalWithdrawn2, uint256 availableToWithdraw2) = profileRegistry.getCreatorEarnings(creator, address(usdc));
        assertEq(totalEarned2, 100 * 10**6); // Total earned from both purchases
        assertEq(totalWithdrawn2, 50 * 10**6); // Only first withdrawal
        assertEq(availableToWithdraw2, 50 * 10**6); // Second purchase available to withdraw
        
        // Creator withdraws second earnings
        vm.prank(creator);
        profileRegistry.withdrawEarnings(address(usdc), 50 * 10**6);
        
        // Now creator should have full amount minus platform fees from both purchases
        uint256 totalPlatformFees = (100 * 10**6 * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedTotalCreatorAmount = 100 * 10**6 - totalPlatformFees;
        assertEq(usdc.balanceOf(creator), creatorBalanceBefore + expectedTotalCreatorAmount);
    }
    
    function testInvalidSignature() public {
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "invalid-signature-test",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.ONE_TIME,
            amount: 100 * 10**6, // 100 USDC
            token: address(usdc),
            expires: block.timestamp + 1 hours,
            metadata: "QmTestHash",
            nonce: 99999
        });
        
        // Sign with wrong private key
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(buyerPrivateKey, ethSignedMessageHash); // Wrong key!
        bytes memory signature = abi.encodePacked(r, s, v);
        
        // Should fail with invalid signature
        vm.prank(buyer);
        vm.expectRevert(RelynkProcessor.RelynkProcessor__InvalidSignature.selector);
        processor.processPayment(linkData, signature, "Should fail", 0);
    }
    
    function testExpiredLink() public {
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "expired-link-test",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.ONE_TIME,
            amount: 100 * 10**6, // 100 USDC
            token: address(usdc),
            expires: block.timestamp - 1, // Already expired
            metadata: "QmTestHash",
            nonce: 88888
        });
        
        bytes32 linkHash = _hashLinkData(linkData);
        bytes32 ethSignedMessageHash = _toEthSignedMessageHash(linkHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(creatorPrivateKey, ethSignedMessageHash);
        bytes memory signature = abi.encodePacked(r, s, v);
        
        // Should fail with expired link
        vm.prank(buyer);
        vm.expectRevert(RelynkProcessor.RelynkProcessor__LinkExpired.selector);
        processor.processPayment(linkData, signature, "Should fail", 0);
    }
    
    // Helper functions
    function _hashLinkData(RelynkProcessor.LinkData memory linkData) internal pure returns (bytes32) {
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
    
    function _toEthSignedMessageHash(bytes32 hash) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", hash));
    }
}
