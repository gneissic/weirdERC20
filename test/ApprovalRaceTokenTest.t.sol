// SPDX-License-Identifier: BSL-1.1
pragma solidity =0.8.28;
import "forge-std/Test.sol";
import { ApprovalRaceToken } from "src/Approval.sol";
contract ApprovalRaceTokenTest is Test {
    ApprovalRaceToken token;
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new ApprovalRaceToken(1000 ether);
        token.transfer(alice, 100 ether);
        token.transfer(bob, 100 ether);
    }

    function testApproveWhenAllowanceIsZero() public {
        vm.prank(alice);
        bool success = token.approve(bob, 50 ether);
        assertTrue(success);
        assertEq(token.allowance(alice, bob), 50 ether);
    }

    function testApproveWhenAllowanceIsNonZeroReverts() public {
        vm.prank(alice);
        token.approve(bob, 50 ether);
        vm.prank(alice);
        vm.expectRevert("unsafe-approve");
        token.approve(bob, 100 ether);
    }

    function testApproveDifferentSpender() public {
        address charlie = address(0x3);
        vm.prank(alice);
        bool success = token.approve(charlie, 25 ether);
        assertTrue(success);
        assertEq(token.allowance(alice, charlie), 25 ether);
    }
}