// License
// SPDX-License-Identifier: MIT

// Solidity version
pragma solidity 0.8.28;

import "lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";


    // 1. StakingToken address
    // 2. Admin
    // 3. Staking fixed amount. Ej: 10 tekens
    // 4. Staking reward period = 1 day

contract StakingApp is Ownable {

    // Variables
    address public stakingToken;
    uint256 public stakingPeriod;
    uint256 public fixedStakingAmount;
    uint256 public rewardPerPeriod;
    mapping(address => uint256) public userBalance;
    mapping(address => uint256) public elapsePeriod;

    // Events
    event ChangeStakingPeriod(uint256 newStakingPeriod_);
    event DepositTokens(address userAdress, uint256 tokenAmountDeposit);
    event WithdrawTokens(address userAdress, uint256 tokenAmountWithdraw);
    event EtherSent(uint256 amount_);

    // Modifiers


    constructor(address stakingToken_, address owner_, uint256 stakingPeriod_, uint256 fixedStakingAmount_, uint256 rewardPerPeriod_) Ownable(owner_) {
        stakingToken = stakingToken_;
        stakingPeriod = stakingPeriod_;
        fixedStakingAmount = fixedStakingAmount_;
        rewardPerPeriod = rewardPerPeriod_;
    }
     
    // Functions
    
    // External functions
    // 1. Deposit 
    function depositTokens(uint256 tokenAmountDeposit_) external payable { 
        require(tokenAmountDeposit_ == fixedStakingAmount, "Incorrect amount");
        require(userBalance[msg.sender] == 0, "User alredy deposited");

        IERC20(stakingToken).transferFrom(msg.sender, address(this), tokenAmountDeposit_);
        userBalance[msg.sender] += tokenAmountDeposit_;
        elapsePeriod[msg.sender] = block.timestamp;

        emit DepositTokens(msg.sender, tokenAmountDeposit_);
    }

    // 2. Withdraw
    function withdrawTokens() external {
        uint256 value_ = userBalance[msg.sender];
        userBalance[msg.sender] = 0;
        IERC20(stakingToken).transfer(msg.sender, value_);

        emit WithdrawTokens(msg.sender, value_);
    }

    // 3. Claim rewards
    function claimRewards() external {
        // 1. Check balance
        require(userBalance[msg.sender] == fixedStakingAmount, "Not staking");

        // 2. Calculate reward amount
        uint256 elapsePeriod_ = block.timestamp - elapsePeriod[msg.sender];
        require(elapsePeriod_ >= stakingPeriod, "Need to wait");

        // 3. Update state
        elapsePeriod[msg.sender] = block.timestamp;

        // 4. Transfer rewards
        (bool success, ) = msg.sender.call{value: rewardPerPeriod}("");
        require(success, "Transfer failed");
        
    }

    receive() external payable onlyOwner {
        emit EtherSent(msg.value);
    }

    
    
    function changeStakingPeriod(uint256 newStakingPeriod_) external onlyOwner {
        stakingPeriod = newStakingPeriod_;

        emit ChangeStakingPeriod(newStakingPeriod_);
    }




    // Internal functions





}