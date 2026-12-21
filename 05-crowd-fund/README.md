# 05 - CrowdFund

A time-locked ETH crowdfunding smart contract where contributors pledge Ether toward a funding goal before a deadline. If the goal is reached, only the creator can claim the funds; if the goal is missed, contributors can claim a refund of their own ETH.

## Concepts Practiced

- Configurable deployment using `constructor` parameters (`_goal`, `_durationInSeconds`) with `immutable` state variables
- On-chain time checks using `block.timestamp` to enforce campaign deadlines
- Separate `totalRaised` tracking and `bool public claimed` state flag to prevent post-claim exploits and double claims
- Per-contributor accounting with `mapping(address => uint256)`
- Checks-Effects-Interactions (CEI) security pattern in both `claim()` and `refund()` with safe `.call{value: amount}("")` transfers
- Access control via `onlyCreator` modifier, custom errors, event logging (`Contributed`, `Claimed`, `Refunded`), and standard Solidity file layout

## What I Tested

- **Goal Reached (`claim` path):** Deployed with a `2` ETH goal and `45`s duration, contributed `1` ETH each from Account 2 and Account 3, verified `claim()` reverted with `CampaignStillActive` before the deadline, confirmed `contribute()` reverted with `CampaignEnded` and `refund()` reverted with `GoalAlreadyReached` after the deadline, called `claim()` from Account 1 to receive `2` ETH, and verified a second `claim()` reverted with `AlreadyClaimed`
- **Goal Missed (`refund` path):** Deployed a second instance with a `2` ETH goal and `45`s duration, contributed `1` ETH from Account 2, waited for the deadline, verified `claim()` reverted with `GoalNotReached`, called `refund()` from Account 2 to recover `1` ETH, and confirmed a second `refund()` reverted with `NothingToRefund`
