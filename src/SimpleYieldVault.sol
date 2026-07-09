// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleYieldVault - deposit ETH, earn yield, withdraw anytime
contract SimpleYieldVault {
    mapping(address => uint256) public balances;
    mapping(address => uint256) public depositTimestamp;
    uint256 public totalDeposited;
    uint256 public yieldRateBps = 500;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount, uint256 yieldPaid);

    function deposit() external payable {
        require(msg.value > 0, "Must deposit > 0");
        balances[msg.sender] += msg.value;
        depositTimestamp[msg.sender] = block.timestamp;
        totalDeposited += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function pendingYield(address user) public view returns (uint256) {
        if (balances[user] == 0) return 0;
        uint256 duration = block.timestamp - depositTimestamp[user];
        return balances[user] * yieldRateBps * duration / (365 days * 10000);
    }

    function withdraw() external {
        uint256 bal = balances[msg.sender];
        require(bal > 0, "No deposit");
        uint256 yield_ = pendingYield(msg.sender);
        uint256 payout = bal + yield_;

        (bool ok, ) = payable(msg.sender).call{value: payout}("");
        require(ok, "Transfer failed");

        balances[msg.sender] = 0;
        depositTimestamp[msg.sender] = 0;
        totalDeposited -= bal;
        emit Withdraw(msg.sender, bal, yield_);
    }

    receive() external payable {}

    function vaultBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
