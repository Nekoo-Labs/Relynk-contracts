// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

import {ProfileRegistry} from "../src/ProfileRegistry.sol";
import {MockUSDC, MockUSDT, MockIDRX} from "../src/MockTokens.sol";
import {RelynkProcessor} from "../src/RelynkProcessor.sol";

contract RelynkTest is Test {
    ProfileRegistry public profileRegistry;
    MockUSDC public mockUSDC;
    MockUSDT public mockUSDT;
    MockIDRX public mockIDRX;
    RelynkProcessor public relynkProcessor;
    
    address public owner;
    address public creator;
    address public user;
    address public feeRecipient;

    uint256 public constant DEFAULT_PLATFORM_FEE_PERCENT = 250; // 2.5%
    uint256 public constant CREATOR_PRIVATE_KEY = 0x1234567890123456789012345678901234567890123456789012345678901234;

    function setUp() public {
        owner = address(this);
        creator = vm.addr(CREATOR_PRIVATE_KEY);
        user = makeAddr("user");
        feeRecipient = makeAddr("feeRecipient");

        // Deploy mock tokens
        mockUSDC = new MockUSDC();
        mockUSDT = new MockUSDT();
        mockIDRX = new MockIDRX();

        // Prepare supported tokens array (Multi-token system)
        address[] memory supportedTokens = new address[](3);
        supportedTokens[0] = address(mockUSDC);
        supportedTokens[1] = address(mockUSDT);
        supportedTokens[2] = address(mockIDRX);

        // Deploy ProfileRegistry with withdrawal-based fees
        profileRegistry = new ProfileRegistry(
            DEFAULT_PLATFORM_FEE_PERCENT,
            feeRecipient,
            supportedTokens
        );

        // Deploy RelynkProcessor (Multi-token system)

        relynkProcessor = new RelynkProcessor(
            DEFAULT_PLATFORM_FEE_PERCENT,
            feeRecipient,
            supportedTokens,
            address(profileRegistry)
        );

        // Authorize RelynkProcessor to record earnings
        profileRegistry.setAuthorizedProcessor(address(relynkProcessor), true);

        // Fund accounts
        vm.deal(creator, 10 ether);
        vm.deal(user, 10 ether);

        // Mint tokens to users for testing
        mockUSDC.mint(user, 10000 * 10**6); // 10k USDC
        mockUSDC.mint(creator, 1000 * 10**6); // 1k USDC for creator
        mockUSDT.mint(user, 10000 * 10**6); // 10k USDT
        mockUSDT.mint(creator, 1000 * 10**6); // 1k USDT for creator
        mockIDRX.mint(user, 100000 * 10**2); // 100k IDRX (2 decimals)
    }
    
    function testProfileRegistration() public {
        vm.startPrank(creator);

        // Test username availability
        assertTrue(profileRegistry.isUsernameAvailable("augment"));

        // Create profile
        profileRegistry.createProfile(
            "augment",
            "QmTestHash123"
        );

        // Verify profile creation
        ProfileRegistry.Profile memory profile = profileRegistry.getProfile("augment");
        assertEq(profile.owner, creator);
        assertEq(profile.ipfsHash, "QmTestHash123");
        assertGt(profile.createdAt, 0);

        // Test username no longer available
        assertFalse(profileRegistry.isUsernameAvailable("augment"));

        vm.stopPrank();
    }
    
    function testFixedPaymentProcessing() public {
        uint256 paymentAmount = 100 * 10**6; // 100 USDC

        // Create a signed payment link (off-chain)
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "test-payment-123",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.ONE_TIME,
            amount: paymentAmount,
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmPaymentMetadata123",
            nonce: 1
        });

        // Creator signs the link data
        bytes32 linkHash = keccak256(abi.encode(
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

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(CREATOR_PRIVATE_KEY, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", linkHash)));
        bytes memory signature = abi.encodePacked(r, s, v);

        // User processes payment
        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), paymentAmount);

        relynkProcessor.processPayment(linkData, signature, "Thanks!", 0);

        // Check that earnings were recorded
        (uint256 totalEarned, uint256 totalWithdrawn, uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDC));

        assertEq(totalEarned, paymentAmount);
        assertEq(totalWithdrawn, 0);
        assertEq(availableToWithdraw, paymentAmount);

        vm.stopPrank();
    }
    
    function testDynamicDonationProcessing() public {
        uint256 donationAmount = 50 * 10**6; // 50 USDC

        // Create a signed donation link (off-chain) with dynamic amount
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "donation-link-456",
            creator: creator,
            linkType: RelynkProcessor.LinkType.DONATION,
            amountType: RelynkProcessor.AmountType.DYNAMIC,
            usageType: RelynkProcessor.UsageType.REUSABLE, // Donations are always reusable
            amount: 0, // Suggested amount (ignored for dynamic)
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmDonationMetadata456",
            nonce: 2
        });

        // Creator signs the link data
        bytes32 linkHash = keccak256(abi.encode(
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

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(CREATOR_PRIVATE_KEY, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", linkHash)));
        bytes memory signature = abi.encodePacked(r, s, v);

        // User processes donation with custom amount
        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), donationAmount);

        relynkProcessor.processDonation(linkData, signature, "Great work!", donationAmount);

        // Check that earnings were recorded
        (uint256 totalEarned, uint256 totalWithdrawn, uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDC));

        assertEq(totalEarned, donationAmount);
        assertEq(availableToWithdraw, donationAmount);

        vm.stopPrank();
    }
    
    function testContentPurchase() public {
        uint256 contentPrice = 25 * 10**6; // 25 USDC

        // Create a signed content link (off-chain)
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "content-article-789",
            creator: creator,
            linkType: RelynkProcessor.LinkType.CONTENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.REUSABLE, // Content is always reusable
            amount: contentPrice,
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmEncryptedArticleContent789",
            nonce: 3
        });

        // Creator signs the link data
        bytes32 linkHash = keccak256(abi.encode(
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

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(CREATOR_PRIVATE_KEY, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", linkHash)));
        bytes memory signature = abi.encodePacked(r, s, v);

        // User purchases content
        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), contentPrice);

        relynkProcessor.purchaseContent(linkData, signature);

        // Check that earnings were recorded
        (uint256 totalEarned, uint256 totalWithdrawn, uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDC));

        assertEq(totalEarned, contentPrice);
        assertEq(availableToWithdraw, contentPrice);

        vm.stopPrank();
    }
    
    function testWithdrawalWithPlatformFee() public {
        uint256 paymentAmount = 100 * 10**6; // 100 USDC

        // Creator needs a profile to withdraw earnings
        vm.startPrank(creator);
        profileRegistry.createProfile("testcreator", "QmTestHash");
        vm.stopPrank();

        // First, transfer USDC to relynkProcessor and then record earnings
        mockUSDC.transfer(address(relynkProcessor), paymentAmount);

        vm.startPrank(address(relynkProcessor));
        mockUSDC.approve(address(profileRegistry), paymentAmount);
        profileRegistry.recordEarnings(creator, address(mockUSDC), paymentAmount);
        vm.stopPrank();

        // Creator withdraws earnings
        vm.startPrank(creator);

        uint256 creatorUsdcBefore = mockUSDC.balanceOf(creator);
        uint256 feeRecipientUsdcBefore = mockUSDC.balanceOf(feeRecipient);

        // Withdraw full amount
        profileRegistry.withdrawEarnings(address(mockUSDC), paymentAmount);

        // Calculate expected amounts (2.5% platform fee)
        uint256 expectedFee = (paymentAmount * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = paymentAmount - expectedFee;

        // Verify balances
        assertEq(mockUSDC.balanceOf(creator), creatorUsdcBefore + expectedCreatorAmount);
        assertEq(mockUSDC.balanceOf(feeRecipient), feeRecipientUsdcBefore + expectedFee);

        // Verify earnings tracking
        (uint256 totalEarned, uint256 totalWithdrawn, uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDC));

        assertEq(totalEarned, paymentAmount);
        assertEq(totalWithdrawn, paymentAmount);
        assertEq(availableToWithdraw, 0);

        vm.stopPrank();
    }

    function testCustomPlatformFee() public {
        // Creator creates profile and sets custom fee
        vm.startPrank(creator);
        profileRegistry.createProfile("creator", "QmCreatorHash");
        profileRegistry.setProfileFeeConfig(true, 500); // 5% custom fee
        vm.stopPrank();

        uint256 paymentAmount = 100 * 10**6; // 100 USDC

        // Transfer USDC to relynkProcessor and simulate earnings
        mockUSDC.transfer(address(relynkProcessor), paymentAmount);

        vm.startPrank(address(relynkProcessor));
        mockUSDC.approve(address(profileRegistry), paymentAmount);
        profileRegistry.recordEarnings(creator, address(mockUSDC), paymentAmount);
        vm.stopPrank();

        // Creator withdraws with custom fee
        vm.startPrank(creator);
        uint256 creatorUsdcBefore = mockUSDC.balanceOf(creator);
        uint256 feeRecipientUsdcBefore = mockUSDC.balanceOf(feeRecipient);

        profileRegistry.withdrawEarnings(address(mockUSDC), paymentAmount);

        // Calculate expected amounts (5% custom fee)
        uint256 expectedFee = (paymentAmount * 500) / 10000; // 5%
        uint256 expectedCreatorAmount = paymentAmount - expectedFee;

        // Verify balances
        assertEq(mockUSDC.balanceOf(creator), creatorUsdcBefore + expectedCreatorAmount);
        assertEq(mockUSDC.balanceOf(feeRecipient), feeRecipientUsdcBefore + expectedFee);

        vm.stopPrank();
    }

    function testMultiTokenSupport() public {
        uint256 usdcAmount = 100 * 10**6; // 100 USDC
        uint256 idrxAmount = 1000 * 10**2; // 1000 IDRX (2 decimals)

        // Creator needs a profile to withdraw earnings
        vm.startPrank(creator);
        profileRegistry.createProfile("multicreator", "QmMultiHash");
        vm.stopPrank();

        // Simulate earnings in both USDC and IDRX
        mockUSDC.transfer(address(relynkProcessor), usdcAmount);
        mockIDRX.transfer(address(relynkProcessor), idrxAmount);

        vm.startPrank(address(relynkProcessor));
        mockUSDC.approve(address(profileRegistry), usdcAmount);
        mockIDRX.approve(address(profileRegistry), idrxAmount);
        profileRegistry.recordEarnings(creator, address(mockUSDC), usdcAmount);
        profileRegistry.recordEarnings(creator, address(mockIDRX), idrxAmount);
        vm.stopPrank();

        // Check earnings for both tokens
        (uint256 usdcEarned, , uint256 usdcAvailable) = profileRegistry.getCreatorEarnings(creator, address(mockUSDC));
        (uint256 idrxEarned, , uint256 idrxAvailable) = profileRegistry.getCreatorEarnings(creator, address(mockIDRX));

        assertEq(usdcEarned, usdcAmount);
        assertEq(usdcAvailable, usdcAmount);
        assertEq(idrxEarned, idrxAmount);
        assertEq(idrxAvailable, idrxAmount);

        // Creator withdraws USDC
        vm.startPrank(creator);
        uint256 creatorUsdcBefore = mockUSDC.balanceOf(creator);
        profileRegistry.withdrawEarnings(address(mockUSDC), usdcAmount);

        // Verify USDC withdrawal (with 2.5% fee)
        uint256 expectedUsdcFee = (usdcAmount * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedUsdcAmount = usdcAmount - expectedUsdcFee;
        assertEq(mockUSDC.balanceOf(creator), creatorUsdcBefore + expectedUsdcAmount);

        // Creator withdraws IDRX
        uint256 creatorIdrxBefore = mockIDRX.balanceOf(creator);
        profileRegistry.withdrawEarnings(address(mockIDRX), idrxAmount);

        // Verify IDRX withdrawal (with 2.5% fee)
        uint256 expectedIdrxFee = (idrxAmount * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedIdrxAmount = idrxAmount - expectedIdrxFee;
        assertEq(mockIDRX.balanceOf(creator), creatorIdrxBefore + expectedIdrxAmount);

        vm.stopPrank();
    }

    function testOneTimeVsReusablePaymentLinks() public {
        uint256 paymentAmount = 50 * 10**6; // 50 USDC

        // Create a completely new creator for this test to avoid interference from other tests
        uint256 newCreatorPrivateKey = 0x1111111111111111111111111111111111111111111111111111111111111111;
        address newCreator = vm.addr(newCreatorPrivateKey);

        // Check initial earnings (should be 0)
        (uint256 initialEarned, , ) = profileRegistry.getCreatorEarnings(newCreator, address(mockUSDC));

        // Test ONE_TIME payment link
        RelynkProcessor.LinkData memory oneTimeLinkData = RelynkProcessor.LinkData({
            linkId: "one-time-payment-123",
            creator: newCreator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.ONE_TIME,
            amount: paymentAmount,
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmOneTimePayment123",
            nonce: 10
        });

        // Creator signs the one-time link
        bytes32 oneTimeLinkHash = keccak256(abi.encode(
            oneTimeLinkData.linkId,
            oneTimeLinkData.creator,
            oneTimeLinkData.linkType,
            oneTimeLinkData.amountType,
            oneTimeLinkData.usageType,
            oneTimeLinkData.amount,
            oneTimeLinkData.token,
            oneTimeLinkData.expires,
            oneTimeLinkData.metadata,
            oneTimeLinkData.nonce
        ));

        (uint8 v1, bytes32 r1, bytes32 s1) = vm.sign(newCreatorPrivateKey, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", oneTimeLinkHash)));
        bytes memory oneTimeSignature = abi.encodePacked(r1, s1, v1);

        // First user pays successfully
        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), paymentAmount);
        relynkProcessor.processPayment(oneTimeLinkData, oneTimeSignature, "First payment", 0);
        vm.stopPrank();

        // Second user tries to pay the same one-time link - should fail
        address user2 = makeAddr("user2");
        mockUSDC.mint(user2, 1000 * 10**6);
        vm.startPrank(user2);
        mockUSDC.approve(address(relynkProcessor), paymentAmount);
        vm.expectRevert(RelynkProcessor.RelynkProcessor__LinkAlreadyUsed.selector);
        relynkProcessor.processPayment(oneTimeLinkData, oneTimeSignature, "Second payment", 0);
        vm.stopPrank();

        // Test REUSABLE payment link
        RelynkProcessor.LinkData memory reusableLinkData = RelynkProcessor.LinkData({
            linkId: "reusable-payment-456",
            creator: newCreator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.REUSABLE,
            amount: paymentAmount,
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmReusablePayment456",
            nonce: 11
        });

        // Creator signs the reusable link
        bytes32 reusableLinkHash = keccak256(abi.encode(
            reusableLinkData.linkId,
            reusableLinkData.creator,
            reusableLinkData.linkType,
            reusableLinkData.amountType,
            reusableLinkData.usageType,
            reusableLinkData.amount,
            reusableLinkData.token,
            reusableLinkData.expires,
            reusableLinkData.metadata,
            reusableLinkData.nonce
        ));

        (uint8 v2, bytes32 r2, bytes32 s2) = vm.sign(newCreatorPrivateKey, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", reusableLinkHash)));
        bytes memory reusableSignature = abi.encodePacked(r2, s2, v2);

        // First user pays successfully
        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), paymentAmount);
        relynkProcessor.processPayment(reusableLinkData, reusableSignature, "First payment", 0);
        vm.stopPrank();

        // Second user pays the same reusable link - should succeed
        vm.startPrank(user2);
        mockUSDC.approve(address(relynkProcessor), paymentAmount);
        relynkProcessor.processPayment(reusableLinkData, reusableSignature, "Second payment", 0);
        vm.stopPrank();

        // Verify new creator received both reusable payments (plus the one-time payment)
        (uint256 finalEarned, , uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(newCreator, address(mockUSDC));

        // Should be exactly 150 USDC:
        // - 50 USDC from one-time payment (first payment)
        // - 50 USDC from reusable payment (first payment)
        // - 50 USDC from reusable payment (second payment)
        uint256 expectedTotal = initialEarned + (paymentAmount * 3); // Three successful payments
        assertEq(finalEarned, expectedTotal);
        assertEq(availableToWithdraw, expectedTotal);
    }

    function testDonationAlwaysDynamic() public {
        // Create a donation link with FIXED amount type (should be ignored)
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "donation-fixed-789",
            creator: creator,
            linkType: RelynkProcessor.LinkType.DONATION,
            amountType: RelynkProcessor.AmountType.FIXED, // This should be ignored
            usageType: RelynkProcessor.UsageType.REUSABLE, // Donations are always reusable
            amount: 100 * 10**6, // This should be ignored
            token: address(mockUSDC),
            expires: block.timestamp + 1 hours,
            metadata: "QmDonationFixed789",
            nonce: 12
        });

        // Creator signs the link
        bytes32 linkHash = keccak256(abi.encode(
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

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(CREATOR_PRIVATE_KEY, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", linkHash)));
        bytes memory signature = abi.encodePacked(r, s, v);

        // User donates a custom amount (different from the "fixed" amount in the link)
        uint256 customDonationAmount = 75 * 10**6; // 75 USDC (different from 100 USDC in link)

        vm.startPrank(user);
        mockUSDC.approve(address(relynkProcessor), customDonationAmount);
        relynkProcessor.processDonation(linkData, signature, "Custom donation!", customDonationAmount);
        vm.stopPrank();

        // Verify the custom amount was used, not the "fixed" amount from the link
        (uint256 totalEarned, , uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDC));

        assertEq(totalEarned, customDonationAmount); // Should be 75 USDC, not 100 USDC
        assertEq(availableToWithdraw, customDonationAmount);
    }

    function testUSDTSupport() public {
        uint256 paymentAmount = 100 * 10**6; // 100 USDT (6 decimals)

        // Create a payment link with USDT
        RelynkProcessor.LinkData memory linkData = RelynkProcessor.LinkData({
            linkId: "usdt-payment-999",
            creator: creator,
            linkType: RelynkProcessor.LinkType.PAYMENT,
            amountType: RelynkProcessor.AmountType.FIXED,
            usageType: RelynkProcessor.UsageType.REUSABLE,
            amount: paymentAmount,
            token: address(mockUSDT),
            expires: block.timestamp + 1 hours,
            metadata: "QmUSDTPayment999",
            nonce: 13
        });

        // Creator signs the link
        bytes32 linkHash = keccak256(abi.encode(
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

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(CREATOR_PRIVATE_KEY, keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", linkHash)));
        bytes memory signature = abi.encodePacked(r, s, v);

        // User pays with USDT
        vm.startPrank(user);
        mockUSDT.approve(address(relynkProcessor), paymentAmount);
        relynkProcessor.processPayment(linkData, signature, "USDT payment", 0);
        vm.stopPrank();

        // Verify USDT earnings were recorded
        (uint256 totalEarned, , uint256 availableToWithdraw) =
            profileRegistry.getCreatorEarnings(creator, address(mockUSDT));

        assertEq(totalEarned, paymentAmount);
        assertEq(availableToWithdraw, paymentAmount);

        // Creator withdraws USDT
        vm.startPrank(creator);
        profileRegistry.createProfile("usdtcreator", "QmUSDTCreatorHash");

        uint256 creatorUsdtBefore = mockUSDT.balanceOf(creator);
        uint256 feeRecipientUsdtBefore = mockUSDT.balanceOf(feeRecipient);

        profileRegistry.withdrawEarnings(address(mockUSDT), paymentAmount);

        // Calculate expected amounts (2.5% platform fee)
        uint256 expectedFee = (paymentAmount * DEFAULT_PLATFORM_FEE_PERCENT) / 10000;
        uint256 expectedCreatorAmount = paymentAmount - expectedFee;

        // Verify USDT balances
        assertEq(mockUSDT.balanceOf(creator), creatorUsdtBefore + expectedCreatorAmount);
        assertEq(mockUSDT.balanceOf(feeRecipient), feeRecipientUsdtBefore + expectedFee);

        vm.stopPrank();
    }
}
