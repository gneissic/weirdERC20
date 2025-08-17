// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity >=0.6.12;

import "forge-std/Test.sol";
import "../src/BlockList.sol";

contract BlockableTokenTest is Test {
    BlockableToken token;
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new BlockableToken(1000);
        token.transfer(alice, 500);
        token.transfer(bob, 200);
    }

    function testTransferFromNotBlocked() public {
        vm.prank(alice);
        token.approve(address(this), 100);
        token.transferFrom(alice, bob, 100);
        assertEq(token.balanceOf(bob), 300);
        assertEq(token.balanceOf(alice), 400);
    }

    function testBlockSrcCannotTransferFrom() public {
        token.isBlocked(alice);
        vm.prank(alice);
        token.approve(address(this), 100);
        vm.expectRevert("blocked");
        token.transferFrom(alice, bob, 100);
    }

    function testBlockDstCannotReceiveTransferFrom() public {
        token.isBlocked(bob);
        vm.prank(alice);
        token.approve(address(this), 100);
        vm.expectRevert("blocked");
        token.transferFrom(alice, bob, 100);
    }

    function testAllowUnblocksUser() public {
        token.isBlocked(alice);
        token.allow(alice);
        vm.prank(alice);
        token.approve(address(this), 100);
        token.transferFrom(alice, bob, 100);
        assertEq(token.balanceOf(bob), 300);
    }

    function testOnlyOwnerCanBlockOrAllow() public {
        vm.prank(alice);
        vm.expectRevert("unauthorised");
        token.isBlocked(bob);

        vm.prank(alice);
        vm.expectRevert("unauthorised");
        token.allow(bob);
    }
}