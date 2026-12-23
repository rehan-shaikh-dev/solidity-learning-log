# 06 - MiniMarketplace

A simple ETH marketplace smart contract where anyone can list items with a name and price, sellers can cancel active listings, and buyers can purchase active items with Ether using the Checks-Effects-Interactions (CEI) pattern.

## Concepts Practiced

- Custom `enum Status { Active, Sold, Cancelled }` to enforce mutually exclusive item states instead of overlapping booleans
- Custom `struct Item` paired with a `nextItemId` counter and `mapping(uint256 => Item)` to manage multiple records in one contract
- Data locations: `calldata` for read-only string inputs (`string calldata _name`) and `storage` pointers (`Item storage item`) to persist struct updates on-chain
- Validating empty strings with `bytes(_name).length == 0` and checking for non-existent records via `item.seller == address(0)`
- Seller-only cancellation in `cancelListing(uint256 _itemId)` with `msg.sender != item.seller` access control
- Checks-Effects-Interactions (CEI) security pattern in `buyItem(uint256 _itemId)` by updating `item.status = Status.Sold` before transferring ETH with `.call{value: item.price}("")`
- Custom errors (`EmptyName`, `ZeroPrice`, `ItemNotFound`, `NotSeller`, `AlreadySold`, `AlreadyCancelled`, `CannotBuyOwnItem`, `IncorrectPayment`, `TransferFailed`) and event logging (`ItemListed`, `ItemSold`, `ItemCancelled`)
- Standard Solidity file layout (`enums & structs → state variables → events → errors → functions`) with no dead code

## What I Tested

- **Listing validation:** Deployed `MiniMarketplace` in Remix VM with Account 1; verified `listItem("", 1000000000000000000)` reverted with `EmptyName` and `listItem("Keyboard", 0)` reverted with `ZeroPrice`
- **Listing happy path:** Listed `"Keyboard"` (`id = 0`) for `1` Ether (`1000000000000000000` wei) from Account 1 and confirmed `nextItemId` incremented to `1` and `items(0)` stored Account 1 as `seller` with `status: 0` (`Active`)
- **Buying validation & happy path:** Verified `buyItem(99)` reverted with `ItemNotFound`, Account 1 calling `buyItem(0)` with `1` Ether reverted with `CannotBuyOwnItem`, and Account 2 sending `0.5` Ether reverted with `IncorrectPayment`; purchased item `0` from Account 2 with `1` Ether, confirming Account 1 received `1` Ether, `items(0)` updated to `status: 1` (`Sold`), and a repeat purchase from Account 3 reverted with `AlreadySold`
- **Cancel guard checks:** Listed `"Mouse"` (`id = 1`) for `1` Ether from Account 1; verified `cancelListing(99)` reverted with `ItemNotFound` and Account 2 calling `cancelListing(1)` reverted with `NotSeller`
- **Cancel happy path & state enforcement:** Called `cancelListing(1)` from Account 1 and confirmed `items(1)` updated to `status: 2` (`Cancelled`) and emitted `ItemCancelled`; verified a second `cancelListing(1)` reverted with `AlreadyCancelled`, Account 2 calling `buyItem(1)` reverted with `AlreadyCancelled`, and Account 1 calling `cancelListing(0)` on the already-sold item reverted with `AlreadySold`
