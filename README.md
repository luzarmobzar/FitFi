🏃‍♂️ **Earn tokens for verified fitness activity!**

FitFi is a blockchain-based fitness reward system built on Stacks that incentivizes users to maintain an active lifestyle by rewarding them with tokens for verified fitness activities.

## 🌟 Features

- **Activity Registration**: Submit fitness activities with details like type, duration, and calories burned
- **Automatic Token Rewards**: Earn FIT tokens based on activity duration and intensity
- **Activity Verification**: Trusted verifiers can confirm submitted activities
- **Token Management**: Full SIP-010 fungible token implementation
- **Activity History**: Track all your fitness activities and rewards on-chain
- **Leaderboards**: Compare your fitness achievements with other users
- **Bonus Multipliers**: Earn bonus rewards for consistent activity streaks

## 🏗️ System Architecture

The FitFi system consists of a single smart contract that manages:

1. **Token Economics**: FIT token minting, transfers, and balance management
2. **Activity Tracking**: Recording and verifying fitness activities
3. **Reward Distribution**: Automatic token rewards based on activity metrics
4. **User Management**: Registration and activity history tracking
5. **Verification System**: Trusted verifier network for activity validation

## 🎯 How It Works

1. **Register**: Users register in the system to start earning rewards
2. **Submit Activity**: Log fitness activities with duration, type, and calories
3. **Verification**: Activities can be verified by trusted verifiers for bonus rewards
4. **Earn Rewards**: Receive FIT tokens automatically based on activity metrics
5. **Track Progress**: Monitor your fitness journey and token earnings

## 🏃‍♀️ Activity Types

- **Cardio**: Running, cycling, swimming (High reward rate)
- **Strength**: Weight training, bodyweight exercises (Medium reward rate)  
- **Flexibility**: Yoga, stretching, pilates (Base reward rate)
- **Sports**: Team sports, individual sports (High reward rate)

## 💎 Token Economics

- **Base Reward**: 10 FIT tokens per hour of activity
- **Verification Bonus**: 50% additional tokens for verified activities
- **Streak Bonus**: Up to 200% bonus for consecutive activity days
- **Activity Multipliers**:
  - Cardio/Sports: 2x multiplier
  - Strength: 1.5x multiplier
  - Flexibility: 1x multiplier

## 📊 Smart Contract Functions

### Public Functions
- `register-user()` - Register as a new user
- `submit-activity()` - Submit a fitness activity
- `verify-activity()` - Verify an activity (verifiers only)
- `claim-streak-bonus()` - Claim bonus for activity streaks
- `transfer()` - Transfer tokens between users
- `get-balance()` - Check token balance

### Read-Only Functions
- `get-user-stats()` - Get user activity statistics
- `get-activity-details()` - Get specific activity information
- `get-total-supply()` - Get total FIT token supply
- `get-leaderboard()` - Get top active users

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- [Stacks Wallet](https://www.hiro.so/wallet)

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd FitFi
```

2. Check contracts
```bash
clarinet check
```

3. Run tests
```bash
clarinet test
```

### Usage

Deploy the contract to Stacks blockchain and interact through:
- Web interface
- Stacks CLI
- Direct contract calls

## 🔧 Development

### Project Structure
```
FitFi/
├── contracts/
│   └── fitness-reward-token.clar
├── tests/
├── settings/
├── docs/
└── README.md
```

### Testing
Run comprehensive tests to verify contract functionality:
```bash
clarinet test
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📝 License

This project is open source and available under the MIT License.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)

---

**Start your fitness journey and earn rewards with FitFi! 🏆**