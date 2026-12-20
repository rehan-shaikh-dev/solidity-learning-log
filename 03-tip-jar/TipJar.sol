// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract TipJar {
    // State variables
    address public immutable owner;

    // Events
    event TipReceived(address from, uint256 amount);
    event Withdrawn(address to, uint256 amount);

    // Errors
    error NotOwner();
    error ZeroAmount();
    error TransferFailed();
    error NothingToWithdraw();

    // Modifier
    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _;
    }

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Functions
    function tip() public payable {
        if (msg.value == 0) {
            revert ZeroAmount();
        }
        emit TipReceived(msg.sender, msg.value);
    }

    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        if (amount == 0) {
            revert NothingToWithdraw();
        }

        (bool success, ) = owner.call{value: amount}("");
        if (!success) {
            revert TransferFailed();
        }
        emit Withdrawn(owner, amount);
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
