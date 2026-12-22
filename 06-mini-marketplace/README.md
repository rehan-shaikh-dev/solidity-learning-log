# 06 - MiniMarketplace

A simple ETH marketplace smart contract where anyone can list items with a name and price, and buyers can purchase listed items with Ether using the Checks-Effects-Interactions (CEI) pattern.

## Concepts Practiced

- Custom `struct Item` paired with a `nextItemId` counter and `mapping(uint256 => Item)` to manage multiple records in one contract
- Data locations: `calldata` for read-only string inputs (`string calldata _name`) and `storage` pointers (`Item storage item`) to persist struct updates on-chain
- Validating empty strings with `bytes(_name).length == 0` and checking for non-existent records via `item.seller == address(0)`
- Checks-Effects-Interactions (CEI) security pattern in `buyItem(uint256 _itemId)` by setting `item.sold = true` before transferring ETH with `.call{value: item.price}("")`
- Custom errors (`EmptyName`, `ZeroPrice`, `ItemNotFound`, `AlreadySold`, `CannotBuyOwnItem`, `IncorrectPayment`, `TransferFailed`) and event logging (`ItemListed`, `ItemSold`)
- Standard Solidity file layout (`structs → state variables → events → errors → functions`) with no dead code

## What I Tested

- Deployed `MiniMarketplace` in Remix VM with Account 1
- Called `listItem("", 1000000000000000000)` and `listItem("Keyboard", 0)` and confirmed they reverted with `EmptyName` and `ZeroPrice`
- Listed `"Keyboard"` for `1` Ether (`1000000000000000000` wei) from Account 1 and confirmed `nextItemId` incremented to `1` and `items(0)` stored Account 1 as `seller` with `sold: false`
- Tested invalid purchase paths: `buyItem(99)` reverted with `ItemNotFound`, Account 1 calling `buyItem(0)` with `1` Ether reverted with `CannotBuyOwnItem`, and Account 2 sending `0.5` Ether reverted with `IncorrectPayment`
- Purchased item `0` from Account 2 with `1` Ether, confirming Account 1 received `1` Ether and `items(0)` updated to `sold: true`
- Attempted to call `buyItem(0)` again from Account 3 with `1` Ether and confirmed it reverted with `AlreadySold`
