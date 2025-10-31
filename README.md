# BlindLottery

**Private lottery with encrypted ticket numbers**

BlindLottery enables privacy-preserving lotteries where ticket numbers remain encrypted throughout the lottery lifecycle. Built on Zama's Fully Homomorphic Encryption Virtual Machine (FHEVM), the platform processes ticket purchases, conducts drawings, and determines winners over encrypted data—revealing winning numbers only after the drawing completes.

---

## Platform Overview

BlindLottery revolutionizes lottery systems by ensuring absolute privacy for ticket holders while maintaining cryptographic verifiability of lottery fairness. Using Zama FHEVM, ticket numbers are encrypted when purchased, remain encrypted during the drawing process, and winners are determined through homomorphic operations without revealing any ticket numbers until the lottery concludes.

**Key Innovation**: Homomorphic winner selection enables fair lottery drawings without exposing ticket numbers to participants, operators, or validators.

---

## Lottery Lifecycle

### Stage 1: Lottery Creation

**Initialization:**
1. Lottery organizer defines parameters:
   - Prize pool amount
   - Ticket price
   - Maximum tickets
   - Drawing date/time
   - Number range (e.g., 1-1000)
2. Smart contract deployed with encrypted initialization
3. Lottery opened for ticket sales
4. FHE public keys distributed for ticket encryption

**Parameters:**
- Prize pool: Total ETH/tokens available
- Ticket price: Cost per ticket
- Capacity: Maximum number of tickets
- Number range: Valid ticket number space
- Drawing mechanism: Random selection method

### Stage 2: Ticket Purchase

**Purchase Process:**
1. Buyer selects desired ticket numbers (or random assignment)
2. Ticket numbers encrypted using FHE public key
3. Encrypted ticket submitted with payment
4. Smart contract stores encrypted ticket
5. Buyer receives encrypted ticket receipt

**Privacy Protection:**
- Ticket numbers encrypted before submission
- Only buyer knows their numbers (if self-selected)
- Contract stores only encrypted ciphertexts
- Operators cannot see ticket numbers

### Stage 3: Lottery Drawing

**Drawing Execution:**
1. Lottery closes at specified time
2. Winning number generated (cryptographically random)
3. Winning number encrypted with FHE
4. Encrypted comparison performed:
   ```solidity
   ebool isWinner = TFHE.eq(encryptedTicket, encryptedWinningNumber);
   ```
5. Winners identified over encrypted data

**Fairness Guarantee:**
- Random number generation on-chain
- Encrypted winner determination
- No manipulation possible
- Cryptographic proof of fairness

### Stage 4: Prize Distribution

**Winner Announcement:**
1. Threshold key holders decrypt winning number
2. Winning number published on-chain
3. Winners can verify their tickets privately
4. Winners claim prizes automatically
5. Remaining funds returned (if applicable)

**Verification:**
- Winners verify privately (decrypt their tickets)
- Public can verify lottery fairness
- Proof of drawing correctness available
- Immutable lottery records

---

## Ticket Types

### Self-Selected Tickets

**Player Chooses Numbers:**
- Buyer selects specific numbers
- Numbers encrypted by buyer
- Buyer knows their numbers
- Privacy from other participants

**Use Case**: Players who want specific numbers (lucky numbers, dates, etc.)

### Random Assignment

**System Assigns Numbers:**
- Random number generation (encrypted)
- Buyer receives encrypted ticket
- Numbers unknown until drawing
- Maximum privacy

**Use Case**: Players who prefer complete privacy

### Combination Tickets

**Multiple Number Sets:**
- Buyers purchase multiple number combinations
- Each combination encrypted separately
- Multiple chances to win
- Encrypted until drawing

**Use Case**: Players seeking higher win probability

---

## Homomorphic Operations

### Ticket Storage

**Encrypted Ticket Structure:**
```solidity
struct EncryptedTicket {
    euint64[] numbers;          // Encrypted ticket numbers
    address buyer;              // Public buyer address
    uint256 purchaseTime;       // Public timestamp
    euint64 encryptedPrice;     // Encrypted ticket price
}
```

### Winner Determination

**Homomorphic Comparison:**
```solidity
function checkWinner(
    euint64 encryptedTicket,
    euint64 encryptedWinningNumber
) internal view returns (ebool) {
    return TFHE.eq(encryptedTicket, encryptedWinningNumber);
}
```

**Multiple Winner Detection:**
```solidity
function findWinners(
    euint64 encryptedWinningNumber,
    EncryptedTicket[] tickets
) internal view returns (uint256[] winners) {
    for (uint i = 0; i < tickets.length; i++) {
        if (TFHE.eq(tickets[i].numbers[0], encryptedWinningNumber)) {
            winners.push(i);
        }
    }
}
```

### Prize Calculation

**Encrypted Prize Distribution:**
```solidity
euint64 prizePerWinner = TFHE.div(totalPrizePool, winnerCount);
```

---

## Smart Contract Architecture

### Core Contracts

**LotteryFactory Contract:**
- Creates new lottery instances
- Manages lottery parameters
- Handles lottery lifecycle

**Lottery Contract:**
- Ticket purchase handling
- Encrypted ticket storage
- Winner determination (homomorphic)
- Prize distribution

**RandomNumberGenerator:**
- Cryptographically secure randomness
- Encrypted random number generation
- Verifiable randomness proofs

### Contract Interface

```solidity
contract BlindLottery {
    struct Lottery {
        uint256 prizePool;
        uint256 ticketPrice;
        euint64[] encryptedTickets;
        euint64 encryptedWinningNumber;
        uint256 drawingTime;
        bool drawn;
    }
    
    function createLottery(
        uint256 prizePool,
        uint256 ticketPrice,
        uint256 maxTickets,
        uint256 drawingTime
    ) external returns (uint256 lotteryId);
    
    function purchaseTicket(
        uint256 lotteryId,
        bytes calldata encryptedNumbers
    ) external payable;
    
    function drawLottery(uint256 lotteryId) external;
    
    function revealWinningNumber(
        uint256 lotteryId,
        bytes calldata decryptionKey
    ) external;
    
    function claimPrize(uint256 lotteryId) external;
    
    function checkTicket(
        uint256 lotteryId,
        bytes calldata encryptedTicket
    ) external view returns (bool isWinner);
}
```

---

## Privacy Model

### Privacy Guarantees

**Ticket Number Privacy:**
- Numbers encrypted at purchase
- Never decrypted during lottery
- Not visible to operators
- Protected from other participants

**Winner Privacy:**
- Winners identified privately
- Winners verify independently
- No public winner list (optional)
- Anonymous prize claims (optional)

**Lottery Fairness:**
- Random number generation verifiable
- Winner determination cryptographically provable
- No manipulation possible
- Transparent lottery mechanics

### What's Public

| Information | Visibility |
|-------------|-----------|
| Lottery parameters | Public (prize, price, capacity) |
| Ticket count | Public (number of tickets sold) |
| Drawing time | Public (when lottery closes) |
| Winning number | Public (after drawing) |
| Winner addresses | Optional (can be private) |

### What's Private

| Information | Privacy |
|------------|---------|
| Ticket numbers | Encrypted until buyer reveals |
| Buyer ticket holdings | Private unless disclosed |
| Purchase timing | Can be obfuscated |
| Winner identities | Optional privacy |

---

## Lottery Variants

### Standard Lottery

**Single Winner:**
- One winning number selected
- Single prize distribution
- Simple verification
- Low gas costs

**Example**: Pick a number between 1-1000, winner takes all.

### Multi-Winner Lottery

**Multiple Prizes:**
- Multiple winning numbers
- Prize distribution across winners
- More complex aggregation
- Higher gas costs

**Example**: Top 10 numbers win prizes proportionally.

### Progressive Lottery

**Growing Prize Pool:**
- Prize increases with ticket sales
- Encrypted total tracking
- Dynamic prize calculation
- Homomorphic aggregation

**Example**: Prize pool grows until drawing, winner receives total.

### Combination Lottery

**Multi-Number Selection:**
- Players select multiple numbers
- Winning requires matching all numbers
- Complex homomorphic matching
- Higher computational cost

**Example**: Select 5 numbers, must match all 5 to win.

---

## Security Analysis

### Fairness Guarantees

**Random Number Generation:**
- On-chain cryptographic randomness
- Verifiable random number generation
- No predictable patterns
- Transparent randomness source

**Winner Selection:**
- Homomorphic comparison ensures fairness
- No manipulation of encrypted data
- Cryptographic proof of correctness
- Public verification possible

### Threat Mitigation

**Ticket Manipulation:**
- Encrypted tickets prevent number changes
- Immutable ticket storage
- Cryptographic verification
- No retroactive modifications

**Drawing Manipulation:**
- Encrypted winner determination
- Public randomness source
- Cryptographic proofs
- No operator influence

**Prize Theft:**
- Smart contract escrow
- Automatic prize distribution
- Verifiable prize allocation
- No central custody

---

## Performance Metrics

### Gas Costs

| Operation | Gas Cost | Notes |
|-----------|----------|-------|
| Create lottery | ~400,000 | One-time setup |
| Purchase ticket | ~150,000 | Per ticket |
| Draw lottery | ~500,000 | Winner determination |
| Reveal winner | ~180,000 | Result decryption |
| Claim prize | ~100,000 | Per winner |

### Scalability

**Current Limits:**
- ~1,000 tickets per lottery
- Single drawing per lottery
- Sequential ticket processing

**Optimization Opportunities:**
- Batch ticket processing
- Parallel winner checking
- Layer 2 solutions
- Off-chain aggregation

---

## Use Cases

### Community Lotteries

**Scenario**: Community organization runs fundraising lottery  
**Benefit**: Ticket holders maintain privacy while ensuring fair drawing  
**Example**: Neighborhood lottery for community projects

### Token Lotteries

**Scenario**: DAO runs token-weighted lottery  
**Benefit**: Large holders participate privately without revealing holdings  
**Example**: Governance token lottery with weighted chances

### Promotional Lotteries

**Scenario**: Company runs promotional lottery  
**Benefit**: Participants enter without exposing personal information  
**Example**: Product launch lottery with encrypted entries

### Gaming Lotteries

**Scenario**: Game platform runs reward lottery  
**Benefit**: Players participate without exposing game strategies  
**Example**: In-game achievement lottery with private participation

---

## Getting Started

### Installation

```bash
git clone https://github.com/yourusername/blindlottery.git
cd blindlottery
npm install
```

### Configuration

```bash
cp .env.example .env
# Edit .env with your settings
```

### Deployment

```bash
# Compile contracts
npx hardhat compile

# Deploy to Sepolia
npx hardhat run scripts/deploy.js --network sepolia

# Start frontend
cd frontend
npm install
npm run dev
```

### First Lottery

1. **Create Lottery**: Define prize pool and parameters
2. **Sell Tickets**: Participants purchase encrypted tickets
3. **Close Lottery**: Drawing time arrives
4. **Draw Winners**: Execute encrypted winner determination
5. **Reveal Results**: Publish winning number
6. **Distribute Prizes**: Winners claim automatically

---

## API Reference

### Smart Contract Interface

```solidity
// Create lottery
function createLottery(
    uint256 prizePool,
    uint256 ticketPrice,
    uint256 maxTickets,
    uint256 drawingTime
) external returns (uint256);

// Purchase ticket
function purchaseTicket(
    uint256 lotteryId,
    bytes calldata encryptedNumbers
) external payable;

// Draw lottery
function drawLottery(uint256 lotteryId) external;

// Check if ticket wins
function checkTicket(
    uint256 lotteryId,
    bytes calldata encryptedTicket
) external view returns (bool);

// Claim prize
function claimPrize(uint256 lotteryId) external;
```

### JavaScript SDK

```typescript
import { BlindLottery } from '@blindlottery/sdk';

const client = new BlindLottery({
  provider: window.ethereum,
  contractAddress: '0x...',
});

// Create lottery
const lotteryId = await client.createLottery({
  prizePool: ethers.utils.parseEther('10'),
  ticketPrice: ethers.utils.parseEther('0.1'),
  maxTickets: 100,
  drawingTime: Date.now() + 7 * 24 * 60 * 60 * 1000,
});

// Purchase ticket
const encrypted = await client.encryptTicket([1, 2, 3, 4, 5]);
await client.purchaseTicket(lotteryId, encrypted, {
  value: ethers.utils.parseEther('0.1'),
});

// Check ticket
const isWinner = await client.checkTicket(lotteryId, encrypted);
```

---

## Roadmap

### Q1 2025
- ✅ Core lottery functionality
- ✅ Encrypted ticket system
- ✅ Homomorphic winner determination
- 🔄 Performance optimization

### Q2 2025
- 📋 Multi-winner lotteries
- 📋 Progressive prize pools
- 📋 Mobile application
- 📋 Analytics dashboard

### Q3 2025
- 📋 Cross-chain lotteries
- 📋 Lottery marketplace
- 📋 Enterprise features
- 📋 Advanced lottery types

### Q4 2025
- 📋 Zero-knowledge enhancements
- 📋 Decentralized lottery network
- 📋 Governance framework
- 📋 Post-quantum FHE support

---

## Contributing

We welcome contributions! Priority areas:

- FHE optimization for lottery operations
- Gas cost reduction
- Security audits
- Additional lottery types
- UI/UX improvements
- Documentation

**How to contribute:**
1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add tests
5. Submit a pull request

---

## FAQ

**Q: How private are my ticket numbers if they're on-chain?**  
A: Ticket numbers are encrypted with FHE before submission. Only encrypted ciphertexts are stored on-chain, and winner determination occurs over encrypted data. Your numbers remain private until you choose to reveal them.

**Q: How do I know the lottery is fair?**  
A: Random number generation is on-chain and verifiable. Winner determination uses homomorphic operations that are cryptographically provable. You can verify lottery fairness independently.

**Q: Can I verify if my ticket won?**  
A: Yes! You can check your encrypted ticket against the winning number using the `checkTicket` function. This verification occurs over encrypted data, maintaining privacy.

**Q: What happens if I lose my private key?**  
A: If you lose your private key, you cannot decrypt your ticket to verify if you won. However, if your ticket is a winner, the prize will be claimable by your address (if winner addresses are public) or you can use key recovery mechanisms.

**Q: How expensive is it to run a lottery?**  
A: Creating a lottery costs ~400,000 gas. Each ticket purchase costs ~150,000 gas. Drawing costs ~500,000 gas. Costs scale with number of tickets but can be optimized with batch operations.

---

## License

MIT License - see [LICENSE](LICENSE) file for details.

---

## Acknowledgments

BlindLottery is built on:

- **[Zama FHEVM](https://www.zama.ai/fhevm)**: Fully Homomorphic Encryption Virtual Machine
- **[Zama](https://www.zama.ai/)**: FHE research and development
- **Ethereum Foundation**: Blockchain infrastructure

Built with support from the privacy-preserving gaming and lottery community.

---

## Links

- **Repository**: [GitHub](https://github.com/yourusername/blindlottery)
- **Documentation**: [Full Docs](https://docs.blindlottery.io)
- **Discord**: [Community](https://discord.gg/blindlottery)
- **Twitter**: [@BlindLottery](https://twitter.com/blindlottery)

---

**BlindLottery** - Private tickets, fair drawings, transparent results.

_Powered by Zama FHEVM_

