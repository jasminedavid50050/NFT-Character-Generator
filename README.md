# 🎮 NFT Character Generator

A dynamic NFT character generator built with Clarity smart contracts that creates unique RPG-style characters with randomized stats and progression mechanics.

## 🚀 Features

- **🎯 Dynamic Character Generation**: Mint unique characters with randomized stats and classes
- **⚡ Four Character Classes**: Warriors, Mages, Archers, and Rogues
- **📊 Dynamic Stats**: Strength, Agility, Intelligence, and Luck attributes
- **🆙 Character Progression**: Level up characters and gain experience
- **🏪 NFT Marketplace**: List and buy characters from other players
- **💰 Staking & Rewards**: Earn rewards through character ownership
- **🔒 Secure Trading**: Built-in marketplace with commission system

## 📋 Contract Overview

The NFT Character Generator creates dynamic metadata for each character NFT, including:

- **Character Name**: Player-defined character name
- **Class**: Randomly assigned (Warrior, Mage, Archer, Rogue)
- **Stats**: Randomized attributes (1-100 range)
- **Level**: Starting at level 1, progressible through experience
- **Experience**: Earned through various activities
- **Creator**: Original minter of the character

## 🛠️ Usage Instructions

### 🎲 Minting a Character

```clarity
(contract-call? .nft-character-generator mint-character "YourCharacterName")
```

**Requirements:**
- Pay mint fee (default: 1 STX)
- Maximum 5 characters per user
- Character name must be 50 characters or less

### 📈 Character Progression

**Gain Experience:**
```clarity
(contract-call? .nft-character-generator gain-experience u1 u50)
```

**Level Up:**
```clarity
(contract-call? .nft-character-generator level-up-character u1)
```

### 🏪 Trading Characters

**List for Sale:**
```clarity
(contract-call? .nft-character-generator list-character u1 u5000000)
```

**Buy Character:**
```clarity
(contract-call? .nft-character-generator buy-character u1)
```

**Remove Listing:**
```clarity
(contract-call? .nft-character-generator unlist-character u1)
```

### 📊 Reading Character Data

**Get Character Details:**
```clarity
(contract-call? .nft-character-generator get-character-data u1)
```

**Get Character Owner:**
```clarity
(contract-call? .nft-character-generator get-owner u1)
```

**Get Token URI:**
```clarity
(contract-call? .nft-character-generator get-token-uri u1)
```

## 🎯 Character Classes

| Class | 🎭 Focus | 💪 Strength | 🏃 Agility | 🧠 Intelligence | 🍀 Luck |
|-------|----------|-------------|------------|-----------------|---------|
| **Warrior** | Melee Combat | High | Medium | Low | Medium |
| **Mage** | Magic Spells | Low | Low | High | Medium |
| **Archer** | Ranged Combat | Medium | High | Medium | Low |
| **Rogue** | Stealth & Luck | Medium | High | Low | High |

## 🔧 Admin Functions

### 💰 Price Management
```clarity
(contract-call? .nft-character-generator set-mint-price u2000000)
```

### 📊 Commission Settings
```clarity
(contract-call? .nft-character-generator set-commission u500)
```

### 🌐 Metadata URI
```clarity
(contract-call? .nft-character-generator set-base-uri "https://new-api.com/metadata/")
```

### 💸 Withdraw Earnings
```clarity
(contract-call? .nft-character-generator withdraw-earnings)
```

## 🧪 Testing

Run the test suite:
```bash
clarinet test
```

Deploy to testnet:
```bash
clarinet deploy --testnet
```

## 📁 Project Structure

```
NFT-Character-Generator/
├── contracts/
│   └── nft-character-generator.clar
├── tests/
│   └── nft-character-generator_test.ts
├── settings/
│   └── Devnet.toml
├── Clarinet.toml
├── README.md
└── package.json
```

## 🎮 Game Mechanics

### 🆙 Leveling System
- **Experience Required**: Current Level × 100 XP
- **Level Up Benefits**: +1 to all stats
- **Max Level**: No limit

### 💰 Economic Model
- **Mint Price**: 1 STX (configurable)
- **Commission**: 2.5% on marketplace sales
- **Max Supply**: 10,000 characters
- **Mint Limit**: 5 per wallet

### 🎲 Randomization
Character stats are generated using block timestamps and token IDs to ensure unique, unpredictable attributes for each character.

## 🚀 Getting Started

1. **Install Clarinet**
   ```bash
   npm install -g @hirosystems/clarinet
   ```

2. **Clone Repository**
   ```bash
   git clone <repository-url>
   cd NFT-Character-Generator
   ```

3. **Test Contract**
   ```bash
   clarinet test
   ```

4. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

## 📜 License

This project is licensed under the MIT License.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For questions and support, please open an issue in the repository.

---

**Built with ❤️ using Clarity and Stacks blockchain**
