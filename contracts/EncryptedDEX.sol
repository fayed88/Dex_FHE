// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "fhevm/lib/TFHE.sol";
import "fhevm/gateway/GatewayCaller.sol";
import "./EncryptedToken.sol";

contract EncryptedDEX is GatewayCaller {
    struct Pool {
        address tokenA;
        address tokenB;
        euint64 reserveA;
        euint64 reserveB;
        uint256 totalLiquidity;
        bool exists;
    }
    
    struct LiquidityPosition {
        euint64 liquidity;
        uint256 timestamp;
    }
    
    // Pool storage
    mapping(bytes32 => Pool) public pools;
    
    // User liquidity positions
    mapping(address => mapping(bytes32 => LiquidityPosition)) public positions;
    
    // Fee (0.3%)
    uint256 public constant FEE_NUMERATOR = 3;
    uint256 public constant FEE_DENOMINATOR = 1000;
    
    event PoolCreated(address indexed tokenA, address indexed tokenB, bytes32 poolId);
    event Swap(address indexed user, address indexed tokenIn, address indexed tokenOut);
    event LiquidityAdded(address indexed user, bytes32 indexed poolId);
    event LiquidityRemoved(address indexed user, bytes32 indexed poolId);
    
    // Create a new liquidity pool
    function createPool(address tokenA, address tokenB) external returns (bytes32) {
        require(tokenA != tokenB, "Identical tokens");
        require(tokenA != address(0) && tokenB != address(0), "Zero address");
        
        bytes32 poolId = getPoolId(tokenA, tokenB);
        require(!pools[poolId].exists, "Pool exists");
        
        pools[poolId] = Pool({
            tokenA: tokenA < tokenB ? tokenA : tokenB,
            tokenB: tokenA < tokenB ? tokenB : tokenA,
            reserveA: TFHE.asEuint64(0),
            reserveB: TFHE.asEuint64(0),
            totalLiquidity: 0,
            exists: true
        });
        
        emit PoolCreated(tokenA, tokenB, poolId);
        return poolId;
    }
    
    // Add liquidity to pool
    function addLiquidity(
        address tokenA,
        address tokenB,
        einput encryptedAmountA,
        einput encryptedAmountB,
        bytes calldata proofA,
        bytes calldata proofB
    ) external returns (euint64) {
        bytes32 poolId = getPoolId(tokenA, tokenB);
        require(pools[poolId].exists, "Pool doesn't exist");
        
        Pool storage pool = pools[poolId];
        euint64 amountA = TFHE.asEuint64(encryptedAmountA, proofA);
        euint64 amountB = TFHE.asEuint64(encryptedAmountB, proofB);
        
        // Transfer tokens to contract
        EncryptedToken(pool.tokenA).transferFrom(
            msg.sender,
            address(this),
            encryptedAmountA,
            proofA
        );
        EncryptedToken(pool.tokenB).transferFrom(
            msg.sender,
            address(this),
            encryptedAmountB,
            proofB
        );
        
        // Calculate liquidity tokens
        euint64 liquidity;
        if (pool.totalLiquidity == 0) {
            liquidity = TFHE.min(amountA, amountB);
        } else {
            liquidity = TFHE.min(
                TFHE.div(TFHE.mul(amountA, TFHE.asEuint64(pool.totalLiquidity)), pool.reserveA),
                TFHE.div(TFHE.mul(amountB, TFHE.asEuint64(pool.totalLiquidity)), pool.reserveB)
            );
        }
        
        // Update reserves
        pool.reserveA = TFHE.add(pool.reserveA, amountA);
        pool.reserveB = TFHE.add(pool.reserveB, amountB);
        pool.totalLiquidity += 1;
        
        // Update user position
        positions[msg.sender][poolId] = LiquidityPosition({
            liquidity: TFHE.add(positions[msg.sender][poolId].liquidity, liquidity),
            timestamp: block.timestamp
        });
        
        TFHE.allowThis(pool.reserveA);
        TFHE.allowThis(pool.reserveB);
        TFHE.allowThis(positions[msg.sender][poolId].liquidity);
        TFHE.allow(positions[msg.sender][poolId].liquidity, msg.sender);
        
        emit LiquidityAdded(msg.sender, poolId);
        return liquidity;
    }
    
    // Swap tokens (encrypted amounts)
    function swap(
        address tokenIn,
        address tokenOut,
        einput encryptedAmountIn,
        bytes calldata inputProof
    ) external returns (euint64) {
        bytes32 poolId = getPoolId(tokenIn, tokenOut);
        require(pools[poolId].exists, "Pool doesn't exist");
        
        Pool storage pool = pools[poolId];
        euint64 amountIn = TFHE.asEuint64(encryptedAmountIn, inputProof);
        
        bool isTokenAIn = tokenIn == pool.tokenA;
        euint64 reserveIn = isTokenAIn ? pool.reserveA : pool.reserveB;
        euint64 reserveOut = isTokenAIn ? pool.reserveB : pool.reserveA;
        
        // Apply 0.3% fee
        euint64 amountInWithFee = TFHE.mul(amountIn, TFHE.asEuint64(997));
        euint64 numerator = TFHE.mul(reserveOut, amountInWithFee);
        euint64 denominator = TFHE.add(
            TFHE.mul(reserveIn, TFHE.asEuint64(1000)),
            amountInWithFee
        );
        euint64 amountOut = TFHE.div(numerator, denominator);
        
        // Transfer tokens
        EncryptedToken(tokenIn).transferFrom(msg.sender, address(this), encryptedAmountIn, inputProof);
        EncryptedToken(tokenOut)._transfer(address(this), msg.sender, amountOut);
        
        // Update reserves
        if (isTokenAIn) {
            pool.reserveA = TFHE.add(pool.reserveA, amountIn);
            pool.reserveB = TFHE.sub(pool.reserveB, amountOut);
        } else {
            pool.reserveB = TFHE.add(pool.reserveB, amountIn);
            pool.reserveA = TFHE.sub(pool.reserveA, amountOut);
        }
        
        TFHE.allowThis(pool.reserveA);
        TFHE.allowThis(pool.reserveB);
        TFHE.allow(amountOut, msg.sender);
        
        emit Swap(msg.sender, tokenIn, tokenOut);
        return amountOut;
    }
    
    // Get pool ID
    function getPoolId(address tokenA, address tokenB) public pure returns (bytes32) {
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        return keccak256(abi.encodePacked(token0, token1));
    }
    
    // Allow user to view their liquidity
    function allowMeLiquidity(bytes32 poolId) public {
        TFHE.allow(positions[msg.sender][poolId].liquidity, msg.sender);
    }
}