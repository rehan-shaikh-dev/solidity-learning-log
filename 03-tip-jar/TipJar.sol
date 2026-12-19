// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract TipJar{
    address public immutable owner;

    

    constructor(){
        owner = msg.sender;
    }
    error NotOwner();

    modifier onlyOwner(){
        if (msg.sender != owner){
            revert NotOwner(); // Reject if not the owner
        }
        _;
    }

    error ZeroAmount();

    event TipReceived(address from, uint256 amount);

    function tip() public payable {
        if (msg.value == 0) {
            revert ZeroAmount(); // Reject calls that send 0 ETH

        }
        emit TipReceived(msg.sender, msg.value);
    }

    error TransferFailed();

    event Withdrawn(address to, uint256 amount);

    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        (bool success, ) = owner.call{value: amount}("");
        if (!success) {
            revert TransferFailed();
        }
        emit Withdrawn(msg.sender,amount);
    } 

    function getBalance() public view returns(uint256){
        return address(this).balance;
    }

}