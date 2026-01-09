// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import "../contracts/ShareYieldVault.sol";

contract ShareYieldVaultTest is Test {
    ShareYieldVault vault;
    address alice = address(0xA);
    address bob   = address(0xB);

    function setUp() public {
        vault = new ShareYieldVault();
        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);
    }

    function testDepositMintsShares() public {
        vm.prank(alice);
        vault.deposit{value: 10 ether}();

        assertGt(vault.balanceOf(alice), 0);
        assertEq(vault.totalSupply(), vault.balanceOf(alice));
    }

    function testWithdrawReturnsETH() public {
        vm.prank(alice);
        vault.deposit{value: 10 ether}();

        uint256 shares = vault.balanceOf(alice);

        vm.prank(alice);
        vault.withdraw(shares);

        assertEq(vault.balanceOf(alice), 0);
    }

    function testMultipleUsersAccounting() public {
        vm.prank(alice);
        vault.deposit{value: 10 ether}();

        vm.prank(bob);
        vault.deposit{value: 10 ether}();

        assertEq(vault.totalAssets(), 20 ether);
        assertEq(vault.totalSupply(), 20 ether);
    }
}
