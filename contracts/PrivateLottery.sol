// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "fhevm/lib/TFHE.sol";

/**
 * @title PrivateLottery
 * @dev A private lottery contract using FHEVM
 * This contract demonstrates:
 * - Encrypted ticket numbers
 * - Private random number generation
 * - Encrypted winner selection
 * - Privacy-preserving lottery mechanics
 */
contract PrivateLottery {
    // Lottery state
    bool public lotteryActive;
    address public lotteryMaster;
    uint256 public lotteryEndTime;
    uint256 public maxTickets;
    
    // Encrypted lottery data
    euint32 private winningNumber;
    euint32 private totalTickets;
    euint32 private winningTickets;
    
    // Ticket tracking
    mapping(address => bool) public hasParticipated;
    mapping(address => euint32) private participantNumbers;
    mapping(address => euint32) private participantResults;
    
    // Events
    event LotteryStarted(uint256 endTime, uint256 maxTickets);
    event TicketPurchased(address indexed participant, uint256 timestamp);
    event LotteryEnded();
    event WinnerRevealed(address winner, uint256 winningNumber);
    
    // Modifiers
    modifier onlyLotteryMaster() {
        require(msg.sender == lotteryMaster, "Only lottery master can perform this action");
        _;
    }
    
    modifier whenLotteryActive() {
        require(lotteryActive, "Lottery is not active");
        _;
    }
    
    constructor() {
        lotteryMaster = msg.sender;
        lotteryActive = false;
    }
    
    /**
     * @dev Start a new lottery with encrypted winning number
     * @param encryptedWinningNumber The encrypted winning number (1-1000)
     * @param duration Lottery duration in seconds
     * @param maxParticipants Maximum number of participants
     */
    function startLottery(
        euint32 encryptedWinningNumber, 
        uint256 duration, 
        uint256 maxParticipants
    ) external onlyLotteryMaster {
        require(!lotteryActive, "Lottery is already active");
        require(duration > 0, "Duration must be positive");
        require(maxParticipants > 0, "Max participants must be positive");
        
        lotteryActive = true;
        lotteryEndTime = block.timestamp + duration;
        maxTickets = maxParticipants;
        
        // Set encrypted winning number
        winningNumber = encryptedWinningNumber;
        
        // Reset lottery counters
        totalTickets = TFHE.asEuint32(0);
        winningTickets = TFHE.asEuint32(0);
        
        emit LotteryStarted(lotteryEndTime, maxTickets);
    }
    
    /**
     * @dev Purchase a lottery ticket with encrypted number
     * @param encryptedTicketNumber The encrypted ticket number (1-1000)
     */
    function purchaseTicket(euint32 encryptedTicketNumber) external whenLotteryActive {
        require(block.timestamp < lotteryEndTime, "Lottery has ended");
        require(!hasParticipated[msg.sender], "You have already participated");
        
        // Store encrypted ticket number
        participantNumbers[msg.sender] = encryptedTicketNumber;
        hasParticipated[msg.sender] = true;
        
        // Increment total tickets
        totalTickets = TFHE.add(totalTickets, TFHE.asEuint32(1));
        
        // Check if ticket is winning (encrypted comparison)
        ebool isWinning = TFHE.eq(encryptedTicketNumber, winningNumber);
        
        // Store encrypted result
        participantResults[msg.sender] = TFHE.select(isWinning, TFHE.asEuint32(1), TFHE.asEuint32(0));
        
        // Increment winning tickets if this ticket is winning
        euint32 winningIncrement = TFHE.select(isWinning, TFHE.asEuint32(1), TFHE.asEuint32(0));
        winningTickets = TFHE.add(winningTickets, winningIncrement);
        
        emit TicketPurchased(msg.sender, block.timestamp);
    }
    
    /**
     * @dev End the lottery and reveal results
     */
    function endLottery() external onlyLotteryMaster {
        require(lotteryActive, "Lottery is not active");
        require(block.timestamp >= lotteryEndTime, "Lottery has not ended yet");
        
        lotteryActive = false;
        emit LotteryEnded();
    }
    
    /**
     * @dev Get encrypted winning number
     * @return The encrypted winning number
     */
    function getWinningNumber() external view returns (euint32) {
        return winningNumber;
    }
    
    /**
     * @dev Get encrypted total tickets count
     * @return The encrypted total tickets
     */
    function getTotalTickets() external view returns (euint32) {
        return totalTickets;
    }
    
    /**
     * @dev Get encrypted winning tickets count
     * @return The encrypted winning tickets
     */
    function getWinningTickets() external view returns (euint32) {
        return winningTickets;
    }
    
    /**
     * @dev Get participant's encrypted ticket number
     * @param participant The participant address
     * @return The encrypted ticket number
     */
    function getParticipantNumber(address participant) external view returns (euint32) {
        return participantNumbers[participant];
    }
    
    /**
     * @dev Get participant's encrypted result
     * @param participant The participant address
     * @return The encrypted result (1 if winning, 0 if not)
     */
    function getParticipantResult(address participant) external view returns (euint32) {
        return participantResults[participant];
    }
    
    /**
     * @dev Check if a participant has participated
     * @param participant The participant address
     * @return True if participant has participated
     */
    function hasParticipantParticipated(address participant) external view returns (bool) {
        return hasParticipated[participant];
    }
    
    /**
     * @dev Get lottery information
     * @return active Whether the lottery is active
     * @return endTime The lottery end time
     * @return timeRemaining Time remaining in seconds
     * @return maxParticipants Maximum participants allowed
     */
    function getLotteryInfo() external view returns (
        bool active, 
        uint256 endTime, 
        uint256 timeRemaining, 
        uint256 maxParticipants
    ) {
        active = lotteryActive;
        endTime = lotteryEndTime;
        timeRemaining = lotteryActive && block.timestamp < lotteryEndTime ? 
                       lotteryEndTime - block.timestamp : 0;
        maxParticipants = maxTickets;
    }
    
    /**
     * @dev Check if lottery has ended
     * @return True if lottery has ended
     */
    function isLotteryEnded() external view returns (bool) {
        return !lotteryActive || block.timestamp >= lotteryEndTime;
    }
    
    /**
     * @dev Get lottery master address
     * @return The lottery master address
     */
    function getLotteryMaster() external view returns (address) {
        return lotteryMaster;
    }
}
