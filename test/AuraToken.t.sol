// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {DeployAuraToken} from "script/DeployAuraToken.s.sol";
import {AuraToken} from "src/AuraToken.sol";

contract AuraTokenTest is Test {
    AuraToken public auraToken;
    DeployAuraToken public auraTokenDeployer;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");
    address eve = makeAddr("eve");

    uint256 STARTING_BALANCE = 700 ether;

    function setUp() public {
        auraTokenDeployer = new DeployAuraToken();
        auraToken = auraTokenDeployer.run();

        vm.prank(msg.sender);
        auraToken.transfer(bob, STARTING_BALANCE);
    }

    function testTransferUpdatesBalances() public {
        uint256 transferAmount = 10 ether;

        vm.prank(bob);
        auraToken.transfer(alice, transferAmount);

        assertEq(auraToken.balanceOf(alice), transferAmount);
        assertEq(auraToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function testTransferRevertsIfInsufficientBalance() public {
        uint256 transferAmount = STARTING_BALANCE + 1 ether;

        vm.prank(bob);
        vm.expectRevert();
        auraToken.transfer(alice, transferAmount);
    }

    function testApproveSetsAllowance() public {
        uint256 allowanceAmount = 500 ether;

        vm.prank(bob);
        auraToken.approve(alice, allowanceAmount);

        assertEq(auraToken.allowance(bob, alice), allowanceAmount);
    }

    function testTransferFromRespectsAllowance() public {
        uint256 allowanceAmount = 500 ether;
        uint256 transferAmount = 200 ether;

        vm.prank(bob);
        auraToken.approve(alice, allowanceAmount);

        vm.prank(alice);
        auraToken.transferFrom(bob, eve, transferAmount);

        assertEq(auraToken.balanceOf(eve), transferAmount);
        assertEq(auraToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
        assertEq(
            auraToken.allowance(bob, alice),
            allowanceAmount - transferAmount
        );
    }

    function testTransferFromRevertsIfAllowanceExceeded() public {
        uint256 allowanceAmount = 100 ether;

        vm.prank(bob);
        auraToken.approve(alice, allowanceAmount);

        vm.prank(alice);
        vm.expectRevert();
        auraToken.transferFrom(bob, eve, allowanceAmount + 1 ether);
    }

    function testTransferEmitsEvent() public {
        vm.prank(bob);
        vm.expectEmit(true, true, false, true);
        emit Transfer(bob, alice, 10 ether);
        auraToken.transfer(alice, 10 ether);
    }

    function testApprovalEmitsEvent() public {
        vm.prank(bob);
        vm.expectEmit(true, true, false, true);
        emit Approval(bob, alice, 100 ether);
        auraToken.approve(alice, 100 ether);
    }

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );
}
