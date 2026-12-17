//SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;

contract SimpleStorage{
    struct Person{
        string name;
        uint256 favoriteNumber;
    }
    Person[] public listOfPeople;

    mapping(string=>uint256) public NameToFavoriteNumber;

    function addPerson(string memory name , uint256 favoriteNumber) public {
        listOfPeople.push(Person(name,favoriteNumber));
        NameToFavoriteNumber[name] = favoriteNumber;
    }
}