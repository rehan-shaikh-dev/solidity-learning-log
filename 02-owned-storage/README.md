# 02 - OwnedStorage

A simple storage contract where only the contract deployer (owner) can update the stored number.

## Concepts Practiced
- `constructor` and `msg.sender`
- Custom errors (`NotOwner`)
- Access control with a `modifier`
- Logging changes with an `event`
- `immutable` for `owner` (gas savings for a value set once in the constructor)
- Explicit `private` visibility on `favoriteNumber` (with a `retrieve()` getter)



## What I Tested (Remix)
- Deploying saves my address as `owner`.
- Calling `setNumber` from the owner account updates the number and emits an event.
- Calling `setNumber` from a second account reverts with `NotOwner`.
