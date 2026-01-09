// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract ShareYieldVault {
    string public constant name = "Share Yield Vault";
    string public constant symbol = "vETH";
    uint8 public constant decimals = 18;

    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    event Deposit(address indexed user, uint256 assets, uint256 shares);
    event Withdraw(address indexed user, uint256 assets, uint256 shares);
    event Transfer(address indexed from, address indexed to, uint256 shares);

    function totalAssets() public view returns (uint256) {
        return address(this).balance;
    }

    function pricePerShare() public view returns (uint256) {
        if (totalSupply == 0) return 1e18;
        return (totalAssets() * 1e18) / totalSupply;
    }

    function deposit() external payable {
        uint256 assets = msg.value;
        if (assets == 0) revert();

        uint256 sharesToMint;

        if (totalSupply == 0) {
            sharesToMint = assets;
        } else {
            uint256 assetsBefore = totalAssets() - assets;
            sharesToMint = (assets * totalSupply) / assetsBefore;
        }

        if (sharesToMint == 0) revert();

        totalSupply += sharesToMint;
        balanceOf[msg.sender] += sharesToMint;

        emit Deposit(msg.sender, assets, sharesToMint);
        emit Transfer(address(0), msg.sender, sharesToMint);
    }

    function withdraw(uint256 sharesToBurn) external returns (uint256 assets) {
        if (sharesToBurn == 0) revert();
        if (balanceOf[msg.sender] < sharesToBurn) revert();

        uint256 total = totalAssets();
        assets = (sharesToBurn * total) / totalSupply;

        totalSupply -= sharesToBurn;
        balanceOf[msg.sender] -= sharesToBurn;

        (bool ok,) = msg.sender.call{value: assets}("");
        if (!ok) revert();

        emit Withdraw(msg.sender, assets, sharesToBurn);
        emit Transfer(msg.sender, address(0), sharesToBurn);
    }

    receive() external payable {
        revert();
    }
}
