// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity >=0.6.12 <0.9.0;

import "forge-std/Test.sol";
import "../src/TransferFee.sol";

contract TransferFeeTokenTest is Test {
    TransferFeeToken token;
    address alice = address(0x1);
    address bob = address(0x2);
    uint256 initialSupply = 1000 ether;
    uint256 fee = 1 ether;

    function setUp() public {
        token = new TransferFeeToken(initialSupply, fee);
        // Assign all tokens to alice for testing
        token.transfer(alice, initialSupply);
        vm.startPrank(alice);
        token.approve(bob, initialSupply);
        vm.stopPrank();
    }
//fee on transfer assertion will fail
    function testTransferFromDeductsFee() public {
        uint256 transferAmount = 10 ether;
        uint256 expectedReceived = transferAmount - fee;

        vm.startPrank(bob);
        bool success = token.transferFrom(alice, bob, transferAmount);
        vm.stopPrank();

        assertTrue(success);
        assertEq(token.balanceOf(alice), initialSupply - transferAmount);
        assertEq(token.balanceOf(bob), expectedReceived);
        assertEq(token.balanceOf(address(0)), fee);
    }

    function testTransferFromFailsInsufficientBalance() public {
        uint256 transferAmount = initialSupply + 1 ether;
        vm.startPrank(bob);
        vm.expectRevert("insufficient-balance");
        token.transferFrom(alice, bob, transferAmount);
        vm.stopPrank();
    }

    function testTransferFromFailsInsufficientAllowance() public {
        vm.startPrank(alice);
        token.approve(bob, 5 ether);
        vm.stopPrank();

        vm.startPrank(bob);
        vm.expectRevert("insufficient-allowance");
        token.transferFrom(alice, bob, 10 ether);
        vm.stopPrank();
    }

    function testTransferFromMaxAllowanceDoesNotDecrease() public {
        vm.startPrank(alice);
        token.approve(bob, type(uint256).max);
        vm.stopPrank();

        vm.startPrank(bob);
        token.transferFrom(alice, bob, 10 ether);
        vm.stopPrank();

        assertEq(token.allowance(alice, bob), type(uint256).max);
    }

    function testEventsEmittedOnTransferFrom() public {
        vm.startPrank(bob);
        vm.expectEmit(true, true, false, true);
        emit Transfer(alice, bob, 10 ether - fee);
        vm.expectEmit(true, true, false, true);
        emit Transfer(alice, address(0), fee);
        token.transferFrom(alice, bob, 10 ether);
        vm.stopPrank();
    }

    event Transfer(address indexed from, address indexed to, uint256 value);
}