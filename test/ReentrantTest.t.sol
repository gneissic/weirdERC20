// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity >=0.6.12;

import "forge-std/Test.sol";
import { ReentrantToken } from "src/Reentrant.sol";


// Mock contract to simulate reentrancy
contract ReentrancyAttacker {
    ReentrantToken token;
    bool public shouldFail;

    constructor(ReentrantToken _token) {
        token = _token;
    }

    // Simulate a reentrant call to transferFrom
    function attack(address src, address dst, uint wad) external {
        token.transferFrom(src, dst, wad);
    }

    // Simulate a failing call
    function setShouldFail(bool _shouldFail) external {
        shouldFail = _shouldFail;
    }

    // Fallback to handle external call from transferFrom
    fallback() external {
        if (shouldFail) {
            revert("Simulated failure");
        }
        // Attempt reentrancy
        token.transferFrom(msg.sender, address(this), 1);
    }
}

contract ReentrantTokenTest is Test {
    ReentrantToken token;
    ReentrancyAttacker attacker;
    address user1 = address(0x1);
    address user2 = address(0x2);
    uint initialSupply = 1000 ether;

    function setUp() public {
        // Deploy the ReentrantToken contract
        token = new ReentrantToken(initialSupply);
        // Deploy the attacker contract
        attacker = new ReentrancyAttacker(token);
        // Fund user1 with tokens
        vm.prank(address(this));
        token.transfer(user1, 100 ether);
    }

    // Test basic ERC20 transferFrom functionality
    function testTransferFrom() public {
        uint amount = 10 ether;
        // Approve user2 to spend user1's tokens
        vm.prank(user1);
        token.approve(user2, amount);

        // Perform transferFrom
        vm.prank(user2);
        bool success = token.transferFrom(user1, user2, amount);

        assertTrue(success, "TransferFrom should succeed");
        assertEq(token.balanceOf(user1), 90 ether, "User1 balance incorrect");
        assertEq(token.balanceOf(user2), amount, "User2 balance incorrect");
    }

    // Test setting a target
    function testSetTarget() public {
        bytes memory data = abi.encodeWithSignature("someFunction()");
        address targetAddr = address(attacker);

        // Set target for user1
        vm.prank(user1);
        token.setTarget(targetAddr, data);

        // Verify target was set
        (bytes memory storedData, address storedAddr) = token.targets(user1);
        assertEq(storedAddr, targetAddr, "Target address incorrect");
        assertEq(storedData, data, "Target data incorrect");
    }

    // Test transferFrom with a successful external call
    function testTransferFromWithTarget() public {
        uint amount = 10 ether;
        bytes memory data = abi.encodeWithSignature("someFunction()");
        address targetAddr = address(attacker);

        // Set target for user1
        vm.prank(user1);
        token.setTarget(targetAddr, data);

        // Approve user2 to spend user1's tokens
        vm.prank(user1);
        token.approve(user2, amount);

        // Perform transferFrom
        vm.prank(user2);
        bool success = token.transferFrom(user1, user2, amount);

        assertTrue(success, "TransferFrom with target should succeed");
        assertEq(token.balanceOf(user1), 90 ether, "User1 balance incorrect");
        assertEq(token.balanceOf(user2), amount, "User2 balance incorrect");
    }

    // Test transferFrom with a failing external call
    function testTransferFromWithFailingTarget() public {
        uint amount = 10 ether;
        bytes memory data = abi.encodeWithSignature("someFunction()");
        address targetAddr = address(attacker);

        // Configure attacker to fail
        attacker.setShouldFail(true);

        // Set target for user1
        vm.prank(user1);
        token.setTarget(targetAddr, data);

        // Approve user2 to spend user1's tokens
        vm.prank(user1);
        token.approve(user2, amount);

        // Expect transferFrom to revert due to failing external call
        vm.prank(user2);
        vm.expectRevert("call failed");
        token.transferFrom(user1, user2, amount);
    }

    // Test reentrancy attack
    function testReentrancyAttack() public {
        uint amount = 10 ether;
        bytes memory data = abi.encodeWithSignature("attack(address,address,uint256)", user1, user2, 1);

        // Set attacker as target for user1
        vm.prank(user1);
        token.setTarget(address(attacker), data);

        // Approve user2 to spend user1's tokens
        vm.prank(user1);
        token.approve(user2, amount);

        // Perform transferFrom, which triggers reentrancy
        vm.prank(user2);
        bool success = token.transferFrom(user1, user2, amount);

        assertTrue(success, "TransferFrom with reentrancy should succeed");
        assertEq(token.balanceOf(user1), 89 ether, "User1 balance incorrect after reentrancy");
        assertEq(token.balanceOf(user2), amount - 1, "User2 balance incorrect");
        assertEq(token.balanceOf(address(attacker)), 1, "Attacker balance incorrect");
    }
}