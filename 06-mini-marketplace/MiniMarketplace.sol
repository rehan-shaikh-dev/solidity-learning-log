// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract MiniMarketplace {
    // Type declarations
    enum Status {
        Active,
        Sold,
        Cancelled
    }

    struct Item {
        address seller;
        string name;
        uint256 price;
        Status status;
    }

    // State variables
    uint256 public nextItemId;
    mapping(uint256 => Item) public items;

    // Events
    event ItemListed(uint256 itemId, address seller, string name, uint256 price);
    event ItemSold(uint256 itemId, address buyer, uint256 price);
    event ItemCancelled(uint256 itemId, address seller);

    // Errors
    error EmptyName();
    error ZeroPrice();
    error ItemNotFound();
    error NotSeller();
    error AlreadySold();
    error AlreadyCancelled();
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
            status: Status.Active
        });

        emit ItemListed(itemId, msg.sender, _name, _price);
    }

    function buyItem(uint256 _itemId) public payable {
        Item storage item = items[_itemId];

        // 1. Checks
        if (item.seller == address(0)) {
            revert ItemNotFound();
        }
        if (item.status == Status.Sold) {
            revert AlreadySold();
        }
        if (item.status == Status.Cancelled) {
            revert AlreadyCancelled();
        }
        if (msg.sender == item.seller) {
            revert CannotBuyOwnItem();
        }
        if (msg.value != item.price) {
            revert IncorrectPayment();
        }

        // 2. Effects
        item.status = Status.Sold;

        // 3. Interactions
        (bool success, ) = item.seller.call{value: item.price}("");
        if (!success) {
            revert TransferFailed();
        }

        emit ItemSold(_itemId, msg.sender, item.price);
    }

    function cancelListing(uint256 _itemId) public {
        Item storage item = items[_itemId];

        // 1. Checks
        if (item.seller == address(0)) {
            revert ItemNotFound();
        }
        if (msg.sender != item.seller) {
            revert NotSeller();
        }
        if (item.status == Status.Sold) {
            revert AlreadySold();
        }
        if (item.status == Status.Cancelled) {
            revert AlreadyCancelled();
        }

        // 2. Effects
        item.status = Status.Cancelled;

        emit ItemCancelled(_itemId, msg.sender);
    }
}
