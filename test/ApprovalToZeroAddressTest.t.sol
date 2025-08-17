// SPDX-License-Identifier: MIT
pragma solidity >=0.6.12 <0.9.0;

import "forge-std/Test.sol";
import "../src/ApprovalToZeroAddress.sol";

contract ApprovalToZeroAddressTokenTest is Test {
    ApprovalToZeroAddressToken token;
    address user = address(0xBEEF);

    function setUp() public {
        token = new ApprovalToZeroAddressToken(1000 ether);
    }

    function testApproveNonZeroAddress() public {
        bool success = token.approve(user, 100 ether);
        assertTrue(success, "Approval should succeed for non-zero address");
        assertEq(token.allowance(address(this), user), 100 ether, "Allowance should be set");
    }

    function testApproveZeroAddressReverts() public {
        vm.expectRevert(bytes("no approval for the zero address"));
        token.approve(address(0), 100 ether);
    }
}