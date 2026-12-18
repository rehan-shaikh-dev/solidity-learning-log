// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract OwnedStorage{

    address public immutable owner;
    uint256 private favoriteNumber = 16;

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

    event NumberUpdated(address byWho , uint256 newValue);

    function setNumber(uint256 _favoriteNumber) public onlyOwner{
        favoriteNumber = _favoriteNumber;
        emit NumberUpdated(msg.sender,_favoriteNumber);
    }
    
    function retrieve() public view returns(uint256) {
        return favoriteNumber ;
    }
}