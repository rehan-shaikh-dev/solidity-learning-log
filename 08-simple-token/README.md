# 08 - SimpleToken

A minimal ERC-20 fungible token smart contract implemented from scratch, supporting initial supply minting on deployment, direct token transfers, delegated spending via `approve` + `transferFrom`, owner-only `mint`, and user-initiated `burn`.

## Concepts Practiced

- Core ERC-20 state variables (`name`, `symbol`, `uint8 public constant decimals = 18`, `totalSupply`, `balanceOf`, and nested `allowance` mapping) alongside `address public immutable owner`
- `constant` compile-time values (`decimals`) and `immutable` deployment-time values (`owner`) versus regular storage variables for dynamic `string` metadata initialized with `memory` constructor parameters
- Reusable `internal` helpers (`_transfer` and `_mint`) to keep `constructor`, `mint`, `transfer`, and `transferFrom` DRY while blocking external callers from invoking internal state mutations directly
- Owner-only supply expansion via `mint(address _to, uint256 _amount)` guarded by `onlyOwner`, emitting `Transfer(address(0), _to, _amount)` per ERC-20 minting convention
- User-initiated supply reduction via `burn(uint256 _amount)`, subtracting from `balanceOf[msg.sender]` and `totalSupply` and emitting `Transfer(msg.sender, address(0), _amount)`
- Two-step delegated transfer flow using `approve` and `transferFrom` with cached storage reads (`uint256 currentAllowance = allowance[_from][msg.sender]`) to avoid reading the same storage slot twice
- ERC-20 `returns (bool)` signatures, `indexed` address parameters in `Transfer` and `Approval` events, custom errors (`NotOwner`, `ZeroAmount`, `InvalidAddress`, `InsufficientBalance`, `InsufficientAllowance`), and standard Solidity file layout (`state variables → events → errors → modifiers → constructor → external functions → internal functions`)

## What I Tested

- **Deployment & initial state:** Attempted to deploy with `_initialSupply = 0` and confirmed it reverted with `ZeroAmount`; deployed with `"MyToken"`, `"MTK"`, and `1000` from Account 1, confirming `owner` returned Account 1, `decimals` returned `18`, `totalSupply` returned `1000`, and `balanceOf(Account 1)` returned `1000`
- **Direct `transfer()` checks:** Confirmed `transfer(address(0), 100)` reverted with `InvalidAddress` and `transfer(Account 2, 1500)` reverted with `InsufficientBalance`; transferred `200` tokens from Account 1 to Account 2, confirming `balanceOf(Account 1)` dropped to `800` and `balanceOf(Account 2)` increased to `200`
- **Two-step `approve()` + `transferFrom()` checks:** Confirmed `approve(address(0), 300)` reverted with `InvalidAddress`; approved Account 2 for `300` tokens from Account 1 and verified `allowance(Account 1, Account 2)` returned `300`; verified Account 2 calling `transferFrom(Account 1, Account 3, 400)` reverted with `InsufficientAllowance`; called `transferFrom(Account 1, Account 3, 120)` from Account 2 and confirmed `balanceOf(Account 1)` became `680`, `balanceOf(Account 3)` became `120`, and `allowance(Account 1, Account 2)` dropped to `180`
- **Owner-only `mint()` checks:** Confirmed Account 2 calling `mint(Account 2, 500)` reverted with `NotOwner`, and Account 1 calling `mint(address(0), 100)` and `mint(Account 2, 0)` reverted with `InvalidAddress` and `ZeroAmount`; called `mint(Account 2, 500)` from Account 1 and confirmed `totalSupply` increased by `500`, `balanceOf(Account 2)` increased by `500`, and `Transfer(address(0), Account 2, 500)` was emitted
- **User `burn()` checks:** Confirmed Account 2 calling `burn(0)` reverted with `ZeroAmount` and burning more than its balance reverted with `InsufficientBalance`; called `burn(200)` from Account 2 and confirmed `balanceOf(Account 2)` and `totalSupply` both decreased by `200` while emitting `Transfer(Account 2, address(0), 200)`
