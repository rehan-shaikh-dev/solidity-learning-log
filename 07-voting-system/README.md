# 07 - VotingSystem

A time-bound on-chain voting smart contract where the owner creates proposals with custom deadlines, each address can cast one Yes or No vote per proposal while voting is active, and anyone can check whether a proposal passed once its deadline ends.

## Concepts Practiced

- Nested mapping (`mapping(uint256 => mapping(address => bool)) public hasVoted`) to track per-proposal, per-voter participation and prevent double voting or switching sides without blocking votes on other proposals
- Splitting vote tallying inside `struct Proposal` (`yesVotes`, `noVotes`) and taking a `bool _support` parameter in `vote(uint256 _proposalId, bool _support)`
- Post-deadline result evaluation in `hasPassed(uint256 _proposalId)` enforcing `proposal.yesVotes > proposal.noVotes` (ties fail) and reverting with `VotingStillActive` before the deadline
- `indexed` event parameters in `ProposalCreated(uint256 indexed proposalId, ...)` and `Voted(uint256 indexed proposalId, address indexed voter, bool support)` for searchable transaction logs
- `external` function visibility paired with `string calldata _description` and `storage` pointers (`Proposal storage proposal`) in both state-modifying and `view` functions to reduce gas overhead
- Proposal existence checks via `proposal.deadline == 0`, access control via `immutable owner` and `onlyOwner`, custom errors (`NotOwner`, `EmptyDescription`, `InvalidDuration`, `ProposalNotFound`, `VotingEnded`, `VotingStillActive`, `AlreadyVoted`), and standard Solidity file layout (`structs → state variables → events → errors → modifiers → constructor → functions`)

## What I Tested

- **Owner & input validation:** Deployed in Remix VM with Account 1; verified Account 2 calling `createProposal("Upgrade fee model", 45)` reverted with `NotOwner`, and Account 1 calling `createProposal("", 45)` and `createProposal("Upgrade fee model", 0)` reverted with `EmptyDescription` and `InvalidDuration`
- **Split Yes/No voting & double-vote guard:** Created `"Upgrade fee model"` (`id = 0`, `45`s); called `vote(0, true)` from Account 2 (`yesVotes: 1`, `noVotes: 0`) and `vote(0, false)` from Account 3 (`yesVotes: 1`, `noVotes: 1`); confirmed `hasVoted(0, Account 2)` returned `true`, Account 2 attempting `vote(0, false)` to switch sides reverted with `AlreadyVoted`, and `vote(99, true)` reverted with `ProposalNotFound`
- **Deadline & tie check (`hasPassed`):** Verified `hasPassed(0)` reverted with `VotingStillActive` before the deadline and `hasPassed(99)` reverted with `ProposalNotFound`; after 45 seconds, confirmed `isVotingActive(0)` returned `false`, late voting reverted with `VotingEnded`, and `hasPassed(0)` returned `false` on the `1–1` tie
- **Passing proposal check:** Created a second proposal (`id = 1`, `45`s), cast two `true` votes and one `false` vote, waited 45 seconds, and confirmed `hasPassed(1)` returned `true`
