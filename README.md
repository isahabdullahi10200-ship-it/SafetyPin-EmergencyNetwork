# SafetyPin-EmergencyNetwork

A blockchain-based emergency network system for safety pin dispensers, combining inventory management, emergency repair coordination, and community support through tokenized incentives.

## Overview

SafetyPin-EmergencyNetwork is a comprehensive emergency assistance platform built on the Stacks blockchain using Clarity smart contracts. The system manages safety pin dispensers throughout communities, ensuring quick access to essential repair supplies during wardrobe emergencies while maintaining sustainable inventory levels through community participation.

## Core Features

### 🔧 Safety Pin Registry
- **Dispenser Tracking**: Complete registry of safety pin dispensers with location data
- **Pin Inventory Management**: Real-time tracking of pin counts by size and type
- **Security Monitoring**: Dispenser security status and access control
- **Usage Analytics**: Historical data on pin consumption patterns

### 📊 Supply Management Monitor
- **Stock Level Monitoring**: Automated tracking of pin inventory across all locations
- **Predictive Restocking**: Usage pattern analysis for proactive supply management
- **Size Variety Tracking**: Management of different pin sizes (small, medium, large)
- **Supply Chain Coordination**: Integration with suppliers for automated restocking

### 🚨 Emergency Repair Coordinator
- **Instant Access**: Quick pin dispenser location and availability lookup
- **Emergency Protocols**: Priority access during wardrobe malfunctions
- **Repair Assistance**: Step-by-step guidance for common clothing fixes
- **Community Support**: Network of volunteers for complex repair situations

### 🎁 Quick-Fix Rewards System
- **Token Incentives**: Reward community members for contributions
- **Donation Rewards**: Tokens for pin donations and dispenser maintenance
- **Helper Rewards**: Incentives for assisting with emergency repairs
- **Maintenance Tokens**: Rewards for keeping dispensers stocked and functional

## Smart Contract Architecture

### safety-pin-registry.clar
Main registry contract managing dispenser locations, pin inventory, and access control.

**Key Functions:**
- Register new dispensers
- Update pin inventory
- Track usage patterns
- Manage access permissions

### supply-management-monitor.clar
Monitoring and analytics contract for supply chain management and predictive restocking.

**Key Functions:**
- Monitor stock levels
- Analyze usage patterns
- Trigger restock alerts
- Coordinate with suppliers

## Technical Specifications

- **Blockchain**: Stacks (STX)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest with TypeScript
- **Deployment**: Mainnet, Testnet, and Devnet configurations

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) - JavaScript runtime
- [Git](https://git-scm.com/) - Version control

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/isahabdullahi10200-ship-it/SafetyPin-EmergencyNetwork.git
   cd SafetyPin-EmergencyNetwork
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contract syntax:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   npm test
   ```

## Development Workflow

### Contract Development
1. Create new contracts using: `clarinet contract new <contract-name>`
2. Implement contract logic in `contracts/<contract-name>.clar`
3. Write tests in `tests/<contract-name>_test.ts`
4. Validate contracts with: `clarinet check`

### Testing
Run the test suite to ensure contract functionality:
```bash
npm test
```

### Deployment
Deploy to different networks using Clarinet configurations:
- **Devnet**: Local development environment
- **Testnet**: Public test network
- **Mainnet**: Production network

## Community Impact

### Emergency Preparedness
- **24/7 Availability**: Dispensers accessible at all hours
- **Strategic Locations**: Placed in high-traffic, emergency-prone areas
- **Quick Response**: Immediate access to repair supplies

### Community Building
- **Shared Responsibility**: Community-driven maintenance and stocking
- **Skill Sharing**: Network of repair experts and helpers
- **Social Good**: Supporting community members in need

### Sustainability
- **Resource Optimization**: Efficient distribution and usage tracking
- **Waste Reduction**: Preventing clothing disposal due to minor damages
- **Circular Economy**: Community-based resource sharing model

## Contributing

We welcome contributions from the community! Please see our contributing guidelines and code of conduct.

### Development Process
1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request

## Security Considerations

- Smart contracts audited for security vulnerabilities
- Access control mechanisms for dispenser management
- Inventory tracking to prevent abuse
- Community governance for system updates

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

For questions, support, or partnership opportunities:
- **GitHub**: [@isahabdullahi10200-ship-it](https://github.com/isahabdullahi10200-ship-it)
- **Issues**: [GitHub Issues](https://github.com/isahabdullahi10200-ship-it/SafetyPin-EmergencyNetwork/issues)

## Roadmap

- [ ] Phase 1: Core contract deployment
- [ ] Phase 2: Community pilot program
- [ ] Phase 3: Mobile app integration
- [ ] Phase 4: IoT dispenser connectivity
- [ ] Phase 5: Multi-city expansion

---

*Building a safer, more prepared community, one safety pin at a time.*