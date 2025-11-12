# Watershed Phosphorus Trading Market

## Overview

The Watershed Phosphorus Trading Market is a blockchain-based system for trading nutrient reduction credits. This platform enables farms to generate phosphorus (P) reduction credits that can be traded to point sources (e.g., wastewater treatment plants) that need to offset their nutrient loads. By creating a transparent, verifiable market for nutrient credits, this system incentivizes agricultural best management practices while helping point sources meet regulatory compliance.

## Problem Statement

Phosphorus runoff from agricultural operations contributes significantly to water quality degradation in watersheds. Point sources face strict regulatory requirements for phosphorus discharge, while non-point agricultural sources have greater flexibility and often lower-cost reduction opportunities. A trading market can efficiently allocate reduction efforts where they are most cost-effective.

## Solution

This smart contract system provides three core components:

### 1. Edge-of-Field Oracle
- **Purpose**: Verifies and records phosphorus reduction measurements from agricultural fields
- **Data Sources**: 
  - Tile drain sensors for continuous monitoring
  - Grab samples with laboratory attestations
- **Functionality**:
  - Registers monitoring stations
  - Records sensor data with timestamps
  - Validates lab attestations
  - Calculates reduction credits based on verified measurements

### 2. Equivalency Engine
- **Purpose**: Adjusts raw field measurements for watershed-specific delivery and fate/transport factors
- **Key Features**:
  - Sub-basin specific delivery ratios
  - Fate and transport adjustment factors
  - Geographic position weighting
  - Time-of-year seasonal adjustments
- **Functionality**:
  - Converts edge-of-field reductions to watershed-equivalent credits
  - Accounts for downstream delivery efficiency
  - Applies scientific models for nutrient transport

### 3. AMM Pool (Automated Market Maker)
- **Purpose**: Facilitates decentralized trading of phosphorus credits
- **Features**:
  - Constant product market maker algorithm
  - Time decay mechanism for credit expiration
  - Liquidity pool management
  - Price discovery through supply and demand
- **Functionality**:
  - Allows credit producers to add liquidity
  - Enables point sources to purchase credits
  - Applies time-based depreciation
  - Maintains market liquidity and fair pricing

## Technical Architecture

### Smart Contracts

#### edge-of-field-oracle.clar
Handles sensor data ingestion, validation, and credit generation from field measurements.

#### equivalency-engine.clar
Processes raw credits through watershed-specific adjustment models to generate tradeable credits.

#### amm-pool.clar
Implements automated market maker functionality for credit trading with time decay.

## Use Cases

### For Agricultural Producers
1. Install monitoring equipment at edge-of-field locations
2. Submit verified measurement data through oracle contract
3. Receive phosphorus reduction credits
4. Add credits to liquidity pool for sale
5. Earn revenue from conservation practices

### For Point Sources
1. Determine phosphorus offset requirements
2. Purchase credits from AMM pool
3. Submit credits for regulatory compliance
4. Track credit inventory and expiration

### For Regulators
1. Verify credit authenticity through blockchain records
2. Audit measurement data and adjustments
3. Track watershed-level trading volumes
4. Ensure environmental integrity of trades

## Credit Calculation Example

```
Raw Edge-of-Field Reduction: 100 kg P
Sub-basin Delivery Ratio: 0.75
Fate/Transport Factor: 0.90
Seasonal Adjustment: 1.05

Tradeable Credits = 100 × 0.75 × 0.90 × 1.05 = 70.875 kg P-equivalent
```

## Time Decay Mechanism

Credits have a limited validity period to ensure they represent current reductions:
- Credits retain full value for first 12 months
- Linear decay over months 13-24
- Expired credits automatically removed from circulation

## Market Pricing

The AMM uses a constant product formula:
```
x × y = k

Where:
x = STX liquidity
y = P-credit liquidity
k = constant
```

Price adjusts automatically based on trading activity and available liquidity.

## Benefits

### Environmental
- Verifiable nutrient reductions
- Cost-effective watershed management
- Incentivizes agricultural conservation
- Transparent tracking and reporting

### Economic
- New revenue stream for farmers
- Lower compliance costs for point sources
- Efficient market-based pricing
- Reduced transaction costs through automation

### Technical
- Immutable record keeping
- Automated credit lifecycle management
- Transparent pricing and trading
- Real-time market data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain wallet
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/ibrahimyunusa070mailcom-coder/Watershed-Phosphorus-Trading-Market.git

# Navigate to project directory
cd Watershed-Phosphorus-Trading-Market

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/edge-of-field-oracle_test.ts
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interactions

### Register Monitoring Station
```clarity
(contract-call? .edge-of-field-oracle register-station 
  "Station-001" 
  u123 
  u456 
  "tile-drain")
```

### Submit Measurement Data
```clarity
(contract-call? .edge-of-field-oracle submit-measurement
  "Station-001"
  u100
  u1234567890)
```

### Calculate Adjusted Credits
```clarity
(contract-call? .equivalency-engine calculate-credits
  u100
  u75
  u90
  u105)
```

### Add Liquidity to Pool
```clarity
(contract-call? .amm-pool add-liquidity
  u1000000
  u500)
```

### Purchase Credits
```clarity
(contract-call? .amm-pool swap-stx-for-credits
  u100000
  u10)
```

## Regulatory Compliance

This system is designed to support compliance with water quality trading programs including:
- NPDES permit requirements
- Total Maximum Daily Load (TMDL) programs
- State-specific nutrient trading frameworks
- Voluntary watershed initiatives

## Future Enhancements

- Multi-nutrient support (nitrogen, sediment)
- Mobile app for field data submission
- Integration with remote sensing data
- Machine learning for fraud detection
- Cross-watershed trading capabilities
- Staking mechanisms for long-term conservation

## Contributing

Contributions are welcome! Please see CONTRIBUTING.md for guidelines.

## License

MIT License - see LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub.

## Acknowledgments

- Watershed science research community
- Stacks blockchain ecosystem
- Agricultural conservation practitioners
- Water quality regulators and policy makers
