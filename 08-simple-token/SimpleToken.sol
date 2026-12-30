// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract SimpleToken{
   
    // State-Variables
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
    error ZeroSupply();
    error InvalidAddress();
    error InsufficientBalance();
    error InsufficientAllowance();

    // Constructor
    constructor(string memory _name, string memory _symbol, uint256 _initialSupply){
        if(_initialSupply == 0){
            revert ZeroSupply();
        }
        name = _name;
        symbol = _symbol;
        totalSupply = _initialSupply;
        balanceOf[msg.sender] = _initialSupply;

        emit Transfer(address(0), msg.sender, _initialSupply);
    }

    // External-Functions
    function transfer(address _to, uint256 _amount) external returns (bool) {
        _transfer(msg.sender, _to, _amount);
        return true;
    }

    function approve(address _spender, uint256 _amount) external returns (bool) {
        if (_spender == address(0)) {
            revert InvalidAddress();
        }

        allowance[msg.sender][_spender] = _amount;
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    function transferFrom(address _from, address _to, uint256 _amount) external returns (bool) {
        if (allowance[_from][msg.sender] < _amount) {
            revert InsufficientAllowance();
        }
         allowance[_from][msg.sender] -= _amount;
        _transfer(_from, _to, _amount);
        return true;
    }

    // Internal-Function
    function _transfer(address _from, address _to, uint256 _amount) internal {
        if (_to == address(0)) {
            revert InvalidAddress();
        }
        if (balanceOf[_from] < _amount) {
            revert InsufficientBalance();
        }

        balanceOf[_from] -= _amount;
        balanceOf[_to] += _amount;

        emit Transfer(_from, _to, _amount);
    }
}
