// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import "../contracts/ShareYieldVault.sol";

contract Handler is Test {
    ShareYieldVault vault;
    address[] public users;

    constructor(ShareYieldVault _vault) {
        vault = _vault;

        users.push(makeAddr("user1"));
        users.push(makeAddr("user2"));
        users.push(makeAddr("user3"));

        for (uint256 i = 0; i < users.length; i++) {
            vm.deal(users[i], 100 ether);
        }
    }

    function deposit(uint256 userIndex, uint256 amount) public {
        address user = users[userIndex % users.length];
        amount = bound(amount, 1 ether, 10 ether);

        vm.prank(user);
        vault.deposit{value: amount}();
    }

    function withdraw(uint256 userIndex, uint256 amount) public {
        address user = users[userIndex % users.length];
        uint256 shares = vault.balanceOf(user);
        if (shares == 0) return;

        amount = bound(amount, 1, shares);

        vm.prank(user);
        vault.withdraw(amount);
    }

    function getUsers() public view returns (address[] memory) {
        return users;
    }
}

contract Invariants is Test {
    ShareYieldVault vault;
    Handler handler;

    function setUp() public {
        vault = new ShareYieldVault();
        handler = new Handler(vault);
        targetContract(address(handler));
    }

    function invariant_totalUserClaimsNeverExceedVault() public {
        uint256 totalShares = vault.totalSupply();
        if (totalShares == 0) return;

        uint256 totalAssets = vault.totalAssets();
        address[] memory users = handler.getUsers();

        uint256 sumClaims;
        for (uint256 i = 0; i < users.length; i++) {
            uint256 userShares = vault.balanceOf(users[i]);
            sumClaims += (userShares * totalAssets) / totalShares;
        }

        assertLe(sumClaims, totalAssets);
    }

    function invariant_singleUserClaimNeverExceedsVault() public {
        uint256 totalShares = vault.totalSupply();
        if (totalShares == 0) return;

        uint256 totalAssets = vault.totalAssets();
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            uint256 userShares = vault.balanceOf(users[i]);
            uint256 claimable =
                (userShares * totalAssets) / totalShares;

            assertLe(claimable, totalAssets);
        }
    }
}
