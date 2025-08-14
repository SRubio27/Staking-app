// License
// SPDX-License-Identifier: MIT

// Solidity version
pragma solidity 0.8.28;

import "src/StakingToken.sol";
import "lib/forge-std/src/Test.sol";
import "lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingTokenTest is Test {

    StakingToken stakingToken;
    string name = "Staking token";
    string symbol = "STK";
    address randomUser = vm.addr(1);

    function setUp() public {
        stakingToken = new StakingToken(name, symbol);
    }

    function testStakingTokenMintCorrectly() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 1 ether;
        
        // Token balance previous
        uint256 balanceBefore = IERC20(address(stakingToken)).balanceOf(randomUser);
        stakingToken.mint(amount_);
        // Token balance after
        uint256 balanceAfter = IERC20(address(stakingToken)).balanceOf(randomUser);
        
        assert(balanceAfter - balanceBefore == amount_);
        vm.stopPrank();
    }
}