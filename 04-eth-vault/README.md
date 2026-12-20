# 04 - EthVault

A simple ETH vault smart contract where anyone can deposit Ether, individual balances are tracked per address, and each user can withdraw only their own ETH in full or in part.

## Concepts Practiced

- `mapping(address => uint256)` to track individual user balances separately from total contract balance
- `payable` `deposit()` function using `msg.value` to credit `balances[msg.sender]`
- Checks-Effects-Interactions (CEI) security pattern in `withdraw(uint256 amount)` to prevent reentrancy
- Safe ETH transfers using `.call{value: amount}("")` with a `!success` check
- Custom errors (`ZeroAmount`, `InsufficientBalance`, `TransferFailed`) and event logging (`Deposited`, `Withdrawn`)
- Standard Solidity file layout (`state variables → events → errors → functions`)

## What I Tested

- Deployed `EthVault` in Remix VM and deposited `2` Ether from Account 1 and `1` Ether from Account 2
- Verified `getBalance()` returned `3000000000000000000` wei while `balances` tracked Account 1 (`2` ETH) and Account 2 (`1` ETH) separately
- Attempted to call `withdraw()` from Account 2 for `2` Ether (`2000000000000000000` wei) and confirmed it reverted with `InsufficientBalance`
- Called `withdraw()` from Account 1 for `1` Ether (`1000000000000000000` wei) and confirmed partial withdrawal updated Account 1's balance to `1` ETH and `getBalance()` to `2` ETH
- Called `deposit()` with `0` wei and `withdraw(0)` and confirmed both reverted with `ZeroAmount`
