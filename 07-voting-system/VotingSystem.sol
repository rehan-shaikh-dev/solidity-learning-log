// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract VotingSystem {
    // Type declarations
    struct Proposal {
        string description;
        uint256 yesVotes;
        uint256 noVotes;
        uint256 deadline;
    }

    // State variables
    address public immutable owner;
    uint256 public nextProposalId;
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // Events
    event ProposalCreated(uint256 indexed proposalId, string description, uint256 deadline);
    event Voted(uint256 indexed proposalId, address indexed voter, bool support);

    // Errors
    error NotOwner();
    error EmptyDescription();
    error InvalidDuration();
    error ProposalNotFound();
    error VotingEnded();
    error VotingStillActive();
    error AlreadyVoted();

    // Modifiers
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Functions
    function createProposal(string calldata _description, uint256 _durationInSeconds) external onlyOwner {
        if (bytes(_description).length == 0) revert EmptyDescription();
        if (_durationInSeconds == 0) revert InvalidDuration();

        uint256 proposalId = nextProposalId;
        nextProposalId++;

        uint256 deadline = block.timestamp + _durationInSeconds;
        proposals[proposalId] = Proposal({
            description: _description,
            yesVotes: 0,
            noVotes: 0,
            deadline: deadline
        });

        emit ProposalCreated(proposalId, _description, deadline);
    }

    function vote(uint256 _proposalId, bool _support) external {
        Proposal storage proposal = proposals[_proposalId];

        // Checks
        if (proposal.deadline == 0) revert ProposalNotFound();
        if (block.timestamp >= proposal.deadline) revert VotingEnded();
        if (hasVoted[_proposalId][msg.sender]) revert AlreadyVoted();

        // Effects
        hasVoted[_proposalId][msg.sender] = true;
        if (_support) {
            proposal.yesVotes++;
        } else {
            proposal.noVotes++;
        }

        emit Voted(_proposalId, msg.sender, _support);
    }

    function isVotingActive(uint256 _proposalId) external view returns (bool) {
        Proposal storage proposal = proposals[_proposalId];
        return proposal.deadline != 0 && block.timestamp < proposal.deadline;
    }

    function hasPassed(uint256 _proposalId) external view returns (bool) {
        Proposal storage proposal = proposals[_proposalId];

        if (proposal.deadline == 0) revert ProposalNotFound();
        if (block.timestamp < proposal.deadline) revert VotingStillActive();

        return proposal.yesVotes > proposal.noVotes;
    }
}
