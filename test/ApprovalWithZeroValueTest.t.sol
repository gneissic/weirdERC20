// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "forge-std/Test.sol";
import "../src/ApprovalWithZeroValue.sol";

contract ApprovalWithZeroValueTokenTest is Test {
    ApprovalWithZeroValueToken token;
    address user = address(0xBEEF);

    function setUp() public {
        token = new ApprovalWithZeroValueToken(1000 ether);
        token.transfer(user, 100 ether);
    }

    function testApproveNonZeroValue() public {
        vm.prank(user);
        bool success = token.approve(address(this), 10 ether);
        assertTrue(success, "Approval should succeed for non-zero value");
        assertEq(token.allowance(user, address(this)), 10 ether);
    }

    function testApproveZeroValueReverts() public {
        vm.prank(user);
        vm.expectRevert(bytes("no approval with zero value"));
        token.approve(address(this), 0);
    }
}