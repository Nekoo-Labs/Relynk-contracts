// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {ProfileRegistry} from "../src/ProfileRegistry.sol";
import {MockUSDC} from "../src/MockTokens.sol";

contract ProfileRegistrySecurityTest is Test {
    ProfileRegistry public profileRegistry;
    MockUSDC public usdc;
    
    address public owner;
    address public user1;
    address public user2;
    address public feeRecipient;
    
    uint256 public constant PROFILE_FEE = 0.001 ether;
    
    function setUp() public {
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        feeRecipient = makeAddr("feeRecipient");
        
        // Deploy MockUSDC first
        usdc = new MockUSDC();

        // Prepare supported tokens array
        address[] memory supportedTokens = new address[](1);
        supportedTokens[0] = address(usdc);

        // Deploy ProfileRegistry with withdrawal-based fees
        uint256 defaultPlatformFeePercent = 250; // 2.5% fee on withdrawals
        profileRegistry = new ProfileRegistry(defaultPlatformFeePercent, feeRecipient, supportedTokens);
        
        // Fund users
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }
    
    function testReservedWordsBlocked() public {
        string[10] memory reservedWords = [
            "admin",
            "ADMIN", 
            "root",
            "api",
            "www",
            "system",
            "relynk",
            "official",
            "verified",
            "support"
        ];
        
        vm.startPrank(user1);
        
        for (uint i = 0; i < reservedWords.length; i++) {
            vm.expectRevert(ProfileRegistry.ProfileRegistry__InvalidUsernameFormat.selector);
            profileRegistry.createProfile(reservedWords[i], "QmHash");
        }
        
        vm.stopPrank();
    }
    
    function testSecureUsernameValidation() public {
        vm.startPrank(user1);
        
        // Test underscore at start/end
        vm.expectRevert(ProfileRegistry.ProfileRegistry__InvalidUsernameFormat.selector);
        profileRegistry.createProfile("_invalid", "QmHash");
        
        vm.expectRevert(ProfileRegistry.ProfileRegistry__InvalidUsernameFormat.selector);
        profileRegistry.createProfile("invalid_", "QmHash");
        
        // Test mostly numeric usernames
        vm.expectRevert(ProfileRegistry.ProfileRegistry__InvalidUsernameFormat.selector);
        profileRegistry.createProfile("a123456789", "QmHash");
        
        // Test valid username should work
        profileRegistry.createProfile("valid-user123", "QmHash");
        
        vm.stopPrank();
    }
    
    function testCustomErrors() public {
        vm.startPrank(user1);
        
        // Profile creation is now FREE - no fee required
        // Create a profile first
        profileRegistry.createProfile("testuser", "QmHash");
        
        // Test duplicate username
        vm.stopPrank();
        vm.startPrank(user2);
        vm.expectRevert(ProfileRegistry.ProfileRegistry__UsernameAlreadyTaken.selector);
        profileRegistry.createProfile("testuser", "QmHash");
        
        vm.stopPrank();
        vm.startPrank(user1);
        
        // Test address already has profile
        vm.expectRevert(ProfileRegistry.ProfileRegistry__AddressAlreadyHasProfile.selector);
        profileRegistry.createProfile("another", "QmHash");
        
        vm.stopPrank();
    }
    
    function testSecureTransfers() public {
        vm.startPrank(user1);
        
        // Create profile - now FREE, no fee required
        uint256 balanceBefore = user1.balance;
        profileRegistry.createProfile("testuser", "QmHash");
        uint256 balanceAfter = user1.balance;
        
        // Should not have paid any fee for profile creation
        assertEq(balanceAfter, balanceBefore);
        
        vm.stopPrank();
        
        // Test with different user 
        vm.startPrank(user2);
        uint256 balance2Before = user2.balance;
        profileRegistry.createProfile("testuser2", "QmHash");
        uint256 balance2After = user2.balance;
        
        // Should not have paid any fee for profile creation
        assertEq(balance2After, balance2Before);
        
        vm.stopPrank();
    }
    
    function testOwnerFunctions() public {
        // Test default platform fee percentage update
        uint256 newFeePercent = 300; // 3%
        profileRegistry.updateDefaultPlatformFeePercent(newFeePercent);
        assertEq(profileRegistry.defaultPlatformFeePercent(), newFeePercent);
    }
    
    function testProfileQueries() public {
        vm.startPrank(user1);
        profileRegistry.createProfile("querytest", "QmHashTest");
        vm.stopPrank();
        
        // Test getProfile
        ProfileRegistry.Profile memory profile = profileRegistry.getProfile("querytest");
        assertEq(profile.owner, user1);
        assertEq(profile.ipfsHash, "QmHashTest");
        
        // Test getProfileByOwner
        (ProfileRegistry.Profile memory profile2, string memory username) = profileRegistry.getProfileByOwner(user1);
        assertEq(profile2.owner, user1);
        assertEq(username, "querytest");
        
        // Test username availability
        assertFalse(profileRegistry.isUsernameAvailable("querytest"));
        assertTrue(profileRegistry.isUsernameAvailable("available"));
    }
    
    function testUpdateProfile() public {
        vm.startPrank(user1);
        
        // Create profile
        profileRegistry.createProfile("updatetest", "QmOldHash");
        
        // Update profile
        profileRegistry.updateProfile("QmNewHash");
        
        // Verify update
        ProfileRegistry.Profile memory profile = profileRegistry.getProfile("updatetest");
        assertEq(profile.ipfsHash, "QmNewHash");
        
        vm.stopPrank();
        
        // Test update without profile
        vm.startPrank(user2);
        vm.expectRevert(ProfileRegistry.ProfileRegistry__NoProfileFound.selector);
        profileRegistry.updateProfile("QmSomeHash");
        vm.stopPrank();
    }
    
    // Receive function to accept ETH
    receive() external payable {}
}
