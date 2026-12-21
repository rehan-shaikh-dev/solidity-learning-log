// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract CrowdFund {
    // State variables
    address public immutable creator;
    uint256 public immutable goal;
    uint256 public immutable deadline;
    uint256 public totalRaised;
    bool public claimed;
    mapping(address => uint256) public contributions;

    // Events
    event Contributed(address contributor, uint256 amount);
    event Claimed(address creator, uint256 amount);
    event Refunded(address contributor, uint256 amount);

    // Errors
    error NotCreator();
    error InvalidConfig();
    error ZeroAmount();
    error CampaignEnded();
    error CampaignStillActive();
    error GoalNotReached();
    error GoalAlreadyReached();
    error AlreadyClaimed();
    error NothingToRefund();
    error TransferFailed();

    // Modifiers
    modifier onlyCreator() {
        if (msg.sender != creator) {
            revert NotCreator();
        }
        _;
    }

    // Constructor
    constructor(uint256 _goal, uint256 _durationInSeconds) {
        if (_goal == 0 || _durationInSeconds == 0) {
            revert InvalidConfig();
        }
        creator = msg.sender;
        goal = _goal;
        deadline = block.timestamp + _durationInSeconds;
    }

    // Functions
    function contribute() public payable {
        if (block.timestamp >= deadline) {
            revert CampaignEnded();
        }
        if (msg.value == 0) {
            revert ZeroAmount();
        }

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit Contributed(msg.sender, msg.value);
    }

    function claim() public onlyCreator {
        // 1. Checks
        if (block.timestamp < deadline) {
            revert CampaignStillActive();
        }
        if (totalRaised < goal) {
            revert GoalNotReached();
        }
        if (claimed) {
            revert AlreadyClaimed();
        }

        // 2. Effects
        claimed = true;

        // 3. Interactions
        (bool success, ) = creator.call{value: totalRaised}("");
        if (!success) {
            revert TransferFailed();
        }

        emit Claimed(creator, totalRaised);
    }

    function refund() public {
        uint256 amount = contributions[msg.sender];

        // 1. Checks
        if (block.timestamp < deadline) {
            revert CampaignStillActive();
        }
        if (totalRaised >= goal) {
            revert GoalAlreadyReached();
        }
        if (amount == 0) {
            revert NothingToRefund();
        }

        // 2. Effects
        contributions[msg.sender] = 0;

        // 3. Interactions
        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) {
            revert TransferFailed();
        }

        emit Refunded(msg.sender, amount);
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
