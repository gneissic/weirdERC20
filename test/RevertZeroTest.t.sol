// SPDX-License-Identifier: MIT
pragma solidity >=0.6.12 <0.9.0;

import "forge-std/Test.sol";
import "../src/RevertZero.sol";

contract RevertZeroTokenTest is Test {
    RevertZeroToken token;
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new RevertZeroToken(1000 ether);
        token.transfer(alice, 500 ether);
        token.transfer(bob, 200 ether);
    }

    function testTransferFromNonZeroValue() public {
        vm.prank(alice);
        token.approve(address(this), 100 ether);

        bool success = token.transferFrom(alice, bob, 100 ether);
        assertTrue(success);
        assertEq(token.balanceOf(bob), 300 ether);
        assertEq(token.balanceOf(alice), 400 ether);
    }

    function testTransferFromZeroValueReverts() public {
        vm.prank(alice);
        token.approve(address(this), 100 ether);

        vm.expectRevert(bytes("zero-value-transfer"));
        token.transferFrom(alice, bob, 0);
    }
}