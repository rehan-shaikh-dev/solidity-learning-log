// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract EthVault {
    // State variables
    mapping(address => uint256) public balances;

    // Events
    event Deposited(address from, uint256 amount);
    event Withdrawn(address to, uint256 amount);

    // Errors
    error ZeroAmount();
    error InsufficientBalance();
    error TransferFailed();

    // Functions
    function deposit() public payable {
        if (msg.value == 0) {
            revert ZeroAmount();
        }

        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) public {
        // 1. Checks
        if (amount == 0) {
            revert ZeroAmount();
        }
        if (balances[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        // 2. Effects
        balances[msg.sender] -= amount;

        // 3. Interactions
        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) {
            revert TransferFailed();
        }

        emit Withdrawn(msg.sender, amount);
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
