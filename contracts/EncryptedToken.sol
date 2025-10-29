// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "fhevm/lib/TFHE.sol";
import "fhevm/gateway/GatewayCaller.sol";

contract EncryptedToken is GatewayCaller {
    string public name;
    string public symbol;
    uint8 public decimals = 18;
    
    // Encrypted balances
    mapping(address => euint64) private balances;
    
    // Encrypted allowances
    mapping(address => mapping(address => euint64)) private allowances;
    
    // Total supply (public)
    uint256 public totalSupply;
    
    event Transfer(address indexed from, address indexed to);
    event Approval(address indexed owner, address indexed spender);
    
    constructor(string memory _name, string memory _symbol, uint256 _initialSupply) {
        name = _name;
        symbol = _symbol;
        totalSupply = _initialSupply;
        
        // Mint initial supply to deployer (encrypted)
        balances[msg.sender] = TFHE.asEuint64(_initialSupply);
        TFHE.allowThis(balances[msg.sender]);
    }
    
    // Get encrypted balance
    function balanceOf(address account) public view returns (euint64) {
        return balances[account];
    }
    
    // Transfer encrypted tokens
    function transfer(
        address to,
        einput encryptedAmount,
        bytes calldata inputProof
    ) public returns (bool) {
        euint64 amount = TFHE.asEuint64(encryptedAmount, inputProof);
        _transfer(msg.sender, to, amount);
        return true;
    }
    
    // Internal transfer with encrypted amounts
    function _transfer(address from, address to, euint64 amount) internal {
        require(from != address(0), "Transfer from zero address");
        require(to != address(0), "Transfer to zero address");
        
        // Check sufficient balance (encrypted comparison)
        ebool hasEnough = TFHE.le(amount, balances[from]);
        euint64 newBalanceFrom = TFHE.select(
            hasEnough,
            TFHE.sub(balances[from], amount),
            balances[from]
        );
        euint64 newBalanceTo = TFHE.select(
            hasEnough,
            TFHE.add(balances[to], amount),
            balances[to]
        );
        
        balances[from] = newBalanceFrom;
        balances[to] = newBalanceTo;
        
        TFHE.allowThis(balances[from]);
        TFHE.allowThis(balances[to]);
        TFHE.allow(balances[from], from);
        TFHE.allow(balances[to], to);
        
        emit Transfer(from, to);
    }
    
    // Approve encrypted allowance
    function approve(
        address spender,
        einput encryptedAmount,
        bytes calldata inputProof
    ) public returns (bool) {
        euint64 amount = TFHE.asEuint64(encryptedAmount, inputProof);
        allowances[msg.sender][spender] = amount;
        TFHE.allowThis(amount);
        TFHE.allow(amount, spender);
        
        emit Approval(msg.sender, spender);
        return true;
    }
    
    // Transfer from with encrypted amounts
    function transferFrom(
        address from,
        address to,
        einput encryptedAmount,
        bytes calldata inputProof
    ) public returns (bool) {
        euint64 amount = TFHE.asEuint64(encryptedAmount, inputProof);
        
        // Check allowance
        ebool hasAllowance = TFHE.le(amount, allowances[from][msg.sender]);
        require(TFHE.decrypt(hasAllowance), "Insufficient allowance");
        
        // Decrease allowance
        allowances[from][msg.sender] = TFHE.sub(allowances[from][msg.sender], amount);
        
        _transfer(from, to, amount);
        return true;
    }
    
    // Allow user to view their balance
    function allowMeBalance() public {
        TFHE.allow(balances[msg.sender], msg.sender);
    }
}