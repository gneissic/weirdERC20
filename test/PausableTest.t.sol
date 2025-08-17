// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity >=0.6.12;

import "forge-std/Test.sol";
import "../src/Pausable.sol";

contract PausableTokenTest is Test {
    PausableToken token;
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new PausableToken(1000 ether);
        token.transfer(alice, 100 ether);
        token.transfer(bob, 100 ether);
    }

    function testTransferWhileLive() public {
        vm.prank(alice);
        bool success = token.transfer(bob, 10 ether);
        assertTrue(success);
        assertEq(token.balanceOf(bob), 110 ether);
    }

    function testPausePreventsTransfer() public {
        token.stop();
        vm.prank(alice);
        vm.expectRevert("paused");
        token.transfer(bob, 1 ether);
    }

    function testStartUnpauses() public {
        token.stop();
        token.start();
        vm.prank(alice);
        bool success = token.transfer(bob, 1 ether);
        assertTrue(success);
    }

    function testApproveWhilePaused() public {
        token.stop();
        vm.prank(alice);
        vm.expectRevert("paused");
        token.approve(bob, 10 ether);
    }

    function testTransferFromWhilePaused() public {
        vm.prank(alice);
        token.approve(bob, 10 ether);
        token.stop();
        vm.prank(bob);
        vm.expectRevert("paused");
        token.transferFrom(alice, bob, 1 ether);
    }

    function testOnlyOwnerCanPause() public {
        vm.prank(alice);
        vm.expectRevert("unauthorised");
        token.stop();
    }

    function testOnlyOwnerCanUnpause() public {
        token.stop();
        vm.prank(alice);
        vm.expectRevert("unauthorised");
        token.start();
    }
}