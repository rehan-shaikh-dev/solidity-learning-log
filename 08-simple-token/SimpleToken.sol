// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract SimpleToken {
    // State variables
    address public immutable owner;
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    // Events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // Errors
    error NotOwner();
    error ZeroAmount();
    error InvalidAddress();
    error InsufficientBalance();
    error InsufficientAllowance();

    // Modifiers
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    // Constructor
    constructor(string memory _name, string memory _symbol, uint256 _initialSupply) {
        owner = msg.sender;
        name = _name;
        symbol = _symbol;
        _mint(msg.sender, _initialSupply);
    }

    // External functions
    function transfer(address _to, uint256 _amount) external returns (bool) {
        _transfer(msg.sender, _to, _amount);
        return true;
    }

    function approve(address _spender, uint256 _amount) external returns (bool) {
        if (_spender == address(0)) revert InvalidAddress();

        allowance[msg.sender][_spender] = _amount;
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    function transferFrom(address _from, address _to, uint256 _amount) external returns (bool) {
        uint256 currentAllowance = allowance[_from][msg.sender];
        if (currentAllowance < _amount) revert InsufficientAllowance();

        allowance[_from][msg.sender] = currentAllowance - _amount;
        _transfer(_from, _to, _amount);
        return true;
    }

    function mint(address _to, uint256 _amount) external onlyOwner {
        _mint(_to, _amount);
    }

    function burn(uint256 _amount) external {
        if (_amount == 0) revert ZeroAmount();
        if (balanceOf[msg.sender] < _amount) revert InsufficientBalance();

        balanceOf[msg.sender] -= _amount;
        totalSupply -= _amount;

        emit Transfer(msg.sender, address(0), _amount);
    }

    // Internal functions
    function _transfer(address _from, address _to, uint256 _amount) internal {
        if (_to == address(0)) revert InvalidAddress();
        if (balanceOf[_from] < _amount) revert InsufficientBalance();

        balanceOf[_from] -= _amount;
        balanceOf[_to] += _amount;

        emit Transfer(_from, _to, _amount);
    }

    function _mint(address _to, uint256 _amount) internal {
        if (_to == address(0)) revert InvalidAddress();
        if (_amount == 0) revert ZeroAmount();

        totalSupply += _amount;
        balanceOf[_to] += _amount;

        emit Transfer(address(0), _to, _amount);
    }
}
