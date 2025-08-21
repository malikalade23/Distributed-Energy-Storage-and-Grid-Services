# Distributed Energy Storage and Grid Services

A comprehensive Clarity smart contract system for managing distributed energy storage, grid services, and virtual power plant coordination.

## Overview

This system enables transparent management of battery storage systems, energy arbitrage, demand response programs, and grid stability services. It provides a decentralized platform for energy storage operators to participate in grid services while ensuring fair revenue distribution and performance tracking.

## Core Features

### Battery System Management
- Register and manage battery storage systems
- Track capacity, state of charge, and performance metrics
- Monitor charging/discharging cycles and efficiency

### Energy Arbitrage
- Execute buy-low, sell-high energy trading strategies
- Track arbitrage opportunities and profitability
- Manage energy market participation

### Demand Response Services
- Participate in utility demand response programs
- Respond to grid curtailment requests
- Track participation rewards and compliance

### Grid Stability Services
- Provide frequency regulation services
- Support voltage control and reactive power
- Enable grid balancing and stability

### Virtual Power Plant (VPP)
- Coordinate multiple distributed energy resources
- Aggregate capacity for grid services
- Optimize dispatch and revenue sharing

## Smart Contracts

1. **battery-registry.clar** - Battery system registration and management
2. **energy-arbitrage.clar** - Energy trading and arbitrage operations
3. **demand-response.clar** - Demand response program participation
4. **grid-services.clar** - Grid stability and frequency regulation
5. **vpp-coordinator.clar** - Virtual power plant coordination

## Key Benefits

- **Transparency**: All transactions and performance metrics on-chain
- **Fair Revenue Sharing**: Automated distribution based on contribution
- **Grid Stability**: Enhanced grid reliability through coordinated services
- **Market Access**: Direct participation in energy markets
- **Performance Tracking**: Comprehensive analytics and reporting

## Getting Started

1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy contracts using Clarinet
4. Register battery systems and start participating in grid services

## Architecture

The system uses a modular approach with separate contracts for each major function:
- Battery systems are registered with capacity and location data
- Energy arbitrage tracks market opportunities and executions
- Demand response manages utility program participation
- Grid services coordinate stability and regulation functions
- VPP coordinator aggregates resources for optimal dispatch

## Revenue Model

Revenue is generated through:
- Energy arbitrage profits
- Demand response incentive payments
- Grid service compensation
- Capacity market participation
- Ancillary service provision

All revenue is transparently tracked and distributed based on actual contribution and performance metrics.
