// SPDX-License-Identifier: MIT
pragma solidity >=0.6.12 <0.9.0;

import "forge-std/Test.sol";
import "../src/NoRevert.sol";

contract NoRevertTokenTest is Test {
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    NoRevertToken token;
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new NoRevertToken(1000 ether);
        // Give Alice and Bob some tokens for testing
        token.transfer(alice, 500 ether);
        token.transfer(bob, 200 ether);
    }

    function testInitialSupply() public {
        assertEq(token.totalSupply(), 1000 ether);
        assertEq(token.balanceOf(address(this)), 300 ether);
        assertEq(token.balanceOf(alice), 500 ether);
        assertEq(token.balanceOf(bob), 200 ether);
    }

    function testTransferSuccess() public {
        vm.prank(alice);
        bool success = token.transfer(bob, 100 ether);
        assertTrue(success);
        assertEq(token.balanceOf(alice), 400 ether);
        assertEq(token.balanceOf(bob), 300 ether);
    }

    function testTransferInsufficientBalance() public {
        vm.prank(alice);
        bool success = token.transfer(bob, 1000 ether);
        assertFalse(success);
        assertEq(token.balanceOf(alice), 500 ether);
        assertEq(token.balanceOf(bob), 200 ether);
    }

    function testApproveAndTransferFrom() public {
        vm.prank(alice);
        bool approved = token.approve(address(this), 150 ether);
        assertTrue(approved);

        bool success = token.transferFrom(alice, bob, 150 ether);
        assertTrue(success);
        assertEq(token.balanceOf(alice), 350 ether);
        assertEq(token.balanceOf(bob), 350 ether);
        assertEq(token.allowance(alice, address(this)), 0);
    }

    function testTransferFromInsufficientAllowance() public {
        vm.prank(alice);
        token.approve(address(this), 50 ether);

        bool success = token.transferFrom(alice, bob, 100 ether);
        assertFalse(success);
        assertEq(token.balanceOf(alice), 500 ether);
        assertEq(token.balanceOf(bob), 200 ether);
        assertEq(token.allowance(alice, address(this)), 50 ether);
    }

    function testTransferFromMaxAllowance() public {
        vm.prank(alice);
        token.approve(address(this), type(uint).max);

        bool success = token.transferFrom(alice, bob, 100 ether);
        assertTrue(success);
        assertEq(token.allowance(alice, address(this)), type(uint).max);
    }

    function testApproveEvent() public {
        vm.expectEmit(true, true, false, true);
        emit Approval(alice, bob, 123 ether);
        vm.prank(alice);
        token.approve(bob, 123 ether);
    }

    function testTransferEvent() public {
        vm.expectEmit(true, true, false, true);
        emit Transfer(alice, bob, 50 ether);
        vm.prank(alice);
        token.transfer(bob, 50 ether);
    }
}