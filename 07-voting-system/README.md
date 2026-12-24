# 07 - VotingSystem

A time-bound on-chain voting smart contract where the contract owner creates proposals with custom deadlines, and each address can cast one vote per proposal while voting is active.

## Concepts Practiced

- Nested mapping (`mapping(uint256 => mapping(address => bool)) public hasVoted`) to track per-proposal, per-voter participation without blocking users from voting on other proposals
- `indexed` event parameters in `ProposalCreated(uint256 indexed proposalId, ...)` and `Voted(uint256 indexed proposalId, address indexed voter)` for searchable transaction logs
- `external` function visibility paired with `string calldata _description` to reduce gas overhead on externally called functions
- `storage` pointers (`Proposal storage proposal`) in both state-modifying (`vote`) and `view` (`isVotingActive`) functions to avoid unnecessary memory copies
- Proposal existence checks via `proposal.deadline == 0` and on-chain deadline enforcement with `block.timestamp`
- Access control via `immutable owner` and `onlyOwner`, custom errors (`NotOwner`, `EmptyDescription`, `InvalidDuration`, `ProposalNotFound`, `VotingEnded`, `AlreadyVoted`), and standard Solidity file layout (`structs → state variables → events → errors → modifiers → constructor → functions`)

## What I Tested

- **Owner & input validation:** Deployed in Remix VM with Account 1; verified Account 2 calling `createProposal("Add dark mode", 60)` reverted with `NotOwner`, and Account 1 calling `createProposal("", 60)` and `createProposal("Add dark mode", 0)` reverted with `EmptyDescription` and `InvalidDuration`
- **Proposal creation & active check:** Created `"Proposal A"` (`id = 0`, `45`s) and `"Proposal B"` (`id = 1`, `120`s) from Account 1; confirmed `isVotingActive(0)` returned `true` and `isVotingActive(99)` returned `false`
- **Per-proposal voting & double-vote guard:** Called `vote(0)` from Account 2 and confirmed `proposals(0)` updated to `voteCount: 1`, `hasVoted(0, Account 2)` returned `true`, and `hasVoted(1, Account 2)` remained `false`; verified a second `vote(0)` from Account 2 reverted with `AlreadyVoted` while `vote(1)` from Account 2 succeeded
- **Invalid ID & deadline enforcement:** Confirmed `vote(99)` reverted with `ProposalNotFound`; after waiting 45 seconds, verified `isVotingActive(0)` returned `false` and Account 3 calling `vote(0)` reverted with `VotingEnded`
