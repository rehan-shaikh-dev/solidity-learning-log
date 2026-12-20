# 03 - TipJar

A simple ETH tip jar smart contract where anyone can send Ether and only the contract owner can withdraw the collected balance.

## Concepts Practiced

- `payable` functions and `msg.value` to receive ETH
- `address(this).balance` to read the contract's ETH balance
- Safe ETH transfers using `.call{value: amount}("")` with a `!success` check
- `immutable` state variable for `owner` set in the `constructor`
- Access control via `onlyOwner` modifier and custom errors (`NotOwner`, `ZeroAmount`, `TransferFailed`, `NothingToWithdraw`)
- Logging deposits and withdrawals with `TipReceived` and `Withdrawn` events
- Standard Solidity layout (state variables → events → errors → modifiers → constructor → functions)

## What I Tested

- Deployed `TipJar` in Remix VM with Account 1 as `owner`
- Called `tip()` with `0` wei and verified it reverted with `ZeroAmount`
- Sent `1` Ether from Account 2 via `tip()` and confirmed `getBalance()` updated to `1000000000000000000` wei
- Tried calling `withdraw()` from Account 2 and verified it reverted with `NotOwner`
- Called `withdraw()` from Account 1 and confirmed the ETH transferred to `owner` and `getBalance()` returned to `0`
- Called `withdraw()` while the contract balance was `0` and verified it reverted  `NothingToWithdraw`
