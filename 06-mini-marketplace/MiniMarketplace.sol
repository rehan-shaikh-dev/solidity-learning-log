// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract MiniMarketplace {
    // Struct
    struct Item {
        address seller;
        string name;
        uint256 price;
        bool sold;
    }

    // State Variables
    uint256 public nextItemId;
    mapping(uint256 => Item) public items;

    // Events
    event ItemListed(uint256 itemId, address seller, string name, uint256 price);
    event ItemSold(uint256 itemId, address buyer, uint256 price);

    // Errors
    error EmptyName();
    error ZeroPrice();
    error ItemNotFound();
    error AlreadySold();
    error CannotBuyOwnItem();
    error IncorrectPayment();
    error TransferFailed();

    // Functions
    function listItem(string calldata _name, uint256 _price) public {
        if (bytes(_name).length == 0) {
            revert EmptyName();
        }
        if (_price == 0) {
            revert ZeroPrice();
        }

        uint256 itemId = nextItemId;
        nextItemId++;

        items[itemId] = Item({
            seller: msg.sender,
            name: _name,
            price: _price,
            sold: false
        });

        emit ItemListed(itemId, msg.sender, _name, _price);
    }

    function buyItem(uint256 _itemId) public payable {
        // 1. Load Item
        Item storage item = items[_itemId];

        // 2. Check
        if (item.seller == address(0)) {
            revert ItemNotFound();
        }
        if (item.sold) {
            revert AlreadySold();
        }
        if (msg.sender == item.seller) {
            revert CannotBuyOwnItem();
        }
        if (msg.value != item.price) {
            revert IncorrectPayment();
        }

        // 3. Effect
        item.sold = true;

        // 4. Interaction
        (bool success, ) = payable(item.seller).call{value: item.price}("");
        if (!success) {
            revert TransferFailed();
        }

        emit ItemSold(_itemId, msg.sender, item.price);
    }
}
