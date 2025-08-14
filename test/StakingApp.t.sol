// License
// SPDX-License-Identifier: MIT

// Solidity version
pragma solidity 0.8.28;

import "lib/forge-std/src/Test.sol";
import "../src/StakingToken.sol";
import "../src/StakingApp.sol";

import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";


    // 1. StakingToken address
    // 2. Admin
    // 3. Staking fixed amount. Ej: 10 tekens
    // 4. Staking reward period = 1 day

contract StakingAppTest is Test {

    StakingToken stakingToken;
    StakingApp stakingApp;

    // StakingToken parameters
    string name_ = "Staking Token";
    string symbol_ = "STR";

    // StakingApp parameters
    address owner = vm.addr(1);
    uint256 stakingPeriod = 10000000000000;
    uint256 fixedStakingAmount = 10;
    uint256 rewardPerPeriod = 1 ether;

    address randomUser = vm.addr(2);

    function setUp() external {
        stakingToken = new StakingToken(name_, symbol_);
        stakingApp = new StakingApp(address(stakingToken), owner, stakingPeriod, fixedStakingAmount, rewardPerPeriod);
    }

    function testStakingAppCorrectCorrectlyDeployed() external {
        assert(address(stakingToken) != address(0));
    }

    function testStakingTokenCorrectCorrectlyDeployed() external {
        assert(address(stakingToken) != address(0));
    }

    function testShouldRevertIfNotOwner() external {
        uint256 newStakingPeriod_ = 1;
        
        vm.expectRevert();
        stakingApp.changeStakingPeriod(newStakingPeriod_);
    }    

    function testShouldChangeStakingPeriod() external {
        vm.startPrank(owner);
        uint256 newStakingPeriod_ = 1;
        
        uint256 stakingPeriodBefore_ = stakingApp.stakingPeriod();
        stakingApp.changeStakingPeriod(newStakingPeriod_);   
        uint256 stakingPeriodAfter_ = stakingApp.stakingPeriod(); 

        assert(stakingPeriodBefore_ != newStakingPeriod_);
        assert(stakingPeriodAfter_ == newStakingPeriod_);

        vm.stopPrank();
    }

    function testContractReceiveEtherCorrectly() external {
        vm.startPrank(owner); 
        uint256 etherValue_ = 1 ether;
        vm.deal(owner, etherValue_); // Charge acc w ether

        uint256 balanceBefore_ = address(stakingApp).balance;
        (bool success, ) = address(stakingApp).call{value: etherValue_}("");
        uint256 balanceAfter_ = address(stakingApp).balance;
        require(success, "Transfer failed");

        assert(balanceAfter_ - balanceBefore_ == etherValue_);

        vm.stopPrank();
    }

    function testIcorrectAmountShouldRevert() external {
        vm.startPrank(randomUser);
        uint256 depositAmount_ = 2 ether;

        vm.expectRevert("Incorrect amount");
        stakingApp.depositTokens(depositAmount_);

        vm.stopPrank();
    }

    function testDepositTokensCorrectly() external {
        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);



        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        vm.stopPrank();
    }

    function testUserCanNotDepositMoreThanOnce() external {
        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);

        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        stakingToken.mint(tokenAmount_);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        vm.expectRevert("User alredy deposited");
        stakingApp.depositTokens(tokenAmount_);


        vm.stopPrank();
    }

    //Withdraw function test

    function testCanOnlyWithdrawZeroWithoutDeposit() external {
        vm.startPrank(randomUser);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        stakingApp.withdrawTokens();
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceAfter == userBalanceBefore);

        vm.stopPrank();
    }
    function testWithdrawTokensCorrectly() external {
        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);

        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        uint256 userBalanceBefore2 = IERC20(stakingToken).balanceOf(randomUser);
        uint256 userBalanceInMapping = stakingApp.userBalance(randomUser);
        stakingApp.withdrawTokens();
        uint256 userBalanceAfter2 = IERC20(stakingToken).balanceOf(randomUser);

        assert(userBalanceAfter2 == userBalanceBefore2 + userBalanceInMapping);

        vm.stopPrank();
    }

    // ClaimRewards function test

    function testCanNotClaimIfNotStaking() external {
        vm.startPrank(randomUser);

        vm.expectRevert("Not staking");
        stakingApp.claimRewards();

        vm.stopPrank();
    }

    function testCanNotClaimIfNotElapsedTime() external {
        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);

        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        vm.expectRevert("Need to wait");
        stakingApp.claimRewards();

        vm.stopPrank();
    } 

    function testShouldRevertNoEther() external {
        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);

        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        
        vm.warp(block.timestamp + stakingPeriod);
        vm.expectRevert("Transfer failed");
        stakingApp.claimRewards();

        vm.stopPrank();
    }

    function testCanClaimRewardsCorrectly() external {
        vm.startPrank(owner);
        uint256 etherAmount_ = 10000 ether;
        vm.deal(owner, etherAmount_);
        (bool success, ) = address(stakingApp).call{value: etherAmount_}("");
        vm.stopPrank();

        vm.startPrank(randomUser);

        uint256 tokenAmount_ = stakingApp.fixedStakingAmount();
        stakingToken.mint(tokenAmount_);

        uint256 userBalanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(randomUser);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount_);
        stakingApp.depositTokens(tokenAmount_);
        uint256 userBalanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(randomUser);

        assert(userBalanceAfter - userBalanceBefore == tokenAmount_);
        assert(elapsePeriodBefore == 0);
        assert(elapsePeriodAfter == block.timestamp);

        vm.warp(block.timestamp + stakingPeriod);
        uint256 etherAmountBefore = address(randomUser).balance;
        stakingApp.claimRewards();
        uint256 etherAmountAfter = address(randomUser).balance;
        uint256 elapsePeriod = stakingApp.elapsePeriod(randomUser);
        
        assert(etherAmountAfter - etherAmountBefore == rewardPerPeriod);
        assert(elapsePeriod == block.timestamp);

        vm.stopPrank();
    }
}