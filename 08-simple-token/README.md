# 08 - SimpleToken

A minimal ERC-20 fungible token smart contract implemented from scratch, supporting initial supply minting on deployment, direct token transfers, and delegated spending via the two-step `approve` + `transferFrom` allowance pattern.

## Concepts Practiced

- Core ERC-20 state variables (`name`, `symbol`, `uint8 public constant decimals = 18`, `totalSupply`, `balanceOf`, and nested `allowance` mapping)
- `constant` compile-time values (`decimals`) versus regular storage variables for dynamic `string` metadata initialized with `memory` constructor parameters
- ERC-20 minting convention in the `constructor`, crediting `_initialSupply` to `msg.sender` and emitting `Transfer(address(0), msg.sender, _initialSupply)`
- Two-step delegated transfer flow using `approve(address _spender, uint256 _amount)` and `transferFrom(address _from, address _to, uint256 _amount)` with per-owner, per-spender allowance tracking (`allowance[_from][msg.sender]`)
- Extracting shared balance validation, state updates, and `Transfer` event emission into an `internal` `_transfer()` helper to keep `transfer()` and `transferFrom()` DRY
- ERC-20 `returns (bool)` signatures, `indexed` address parameters in `Transfer` and `Approval` events, custom errors (`ZeroSupply`, `InvalidAddress`, `InsufficientBalance`, `InsufficientAllowance`), and standard Solidity file layout (`state variables → events → errors → constructor → external functions → internal functions`)

## What I Tested

- **Deployment & initial state:** Attempted to deploy with `_initialSupply = 0` and confirmed it reverted with `ZeroSupply`; deployed with `"MyToken"`, `"MTK"`, and `1000` from Account 1, confirming `decimals` returned `18`, `totalSupply` returned `1000`, and `balanceOf(Account 1)` returned `1000`
- **Direct `transfer()` checks:** Confirmed `transfer(address(0), 100)` reverted with `InvalidAddress` and `transfer(Account 2, 1500)` reverted with `InsufficientBalance`; transferred `200` tokens from Account 1 to Account 2, confirming `balanceOf(Account 1)` dropped to `800` and `balanceOf(Account 2)` increased to `200`
- **Two-step `approve()` + `transferFrom()` checks:** Confirmed `approve(address(0), 300)` reverted with `InvalidAddress`; approved Account 2 for `300` tokens from Account 1 and verified `allowance(Account 1, Account 2)` returned `300`; verified Account 2 calling `transferFrom(Account 1, Account 3, 400)` reverted with `InsufficientAllowance`; called `transferFrom(Account 1, Account 3, 120)` from Account 2 and confirmed `balanceOf(Account 1)` became `680`, `balanceOf(Account 3)` became `120`, and `allowance(Account 1, Account 2)` dropped to `180`
