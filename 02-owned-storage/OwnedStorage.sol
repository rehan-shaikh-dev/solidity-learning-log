// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract OwnedStorage{

    address public owner;
    uint256 favoriteNumber = 16;

    constructor(){
        owner = msg.sender;
    }
    
    error NotOwner();

    modifier onlyOwner(){
        if (msg.sender != owner){
            revert NotOwner();
        }
        _;
    }

    event NumberUpdated(address byWho);

    function setNumber(uint256 _favoriteNumber) public onlyOwner{
        favoriteNumber = _favoriteNumber;
        emit NumberUpdated(msg.sender);
    }
    
    function retrieve() public view returns(uint256) {
        return favoriteNumber ;
    }
}