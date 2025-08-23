# 🐟 Decentralized Fisheries Quota System

> **Sustainable fishing through blockchain technology** 🌊

A decentralized system for managing fishing quotas using tokenized NFTs on Bitcoin, preventing overfishing and supporting sustainable marine practices.

## 🎯 Overview

The Decentralized Fisheries Quota System addresses the global overfishing crisis by creating a transparent, corruption-resistant quota enforcement mechanism. Fishing cooperatives and boats receive smart-contract-issued quota NFTs that track catch data verified through IoT buoys or GPS devices.

### 🔧 Core Features

- **📜 Quota NFTs**: Tokenized fishing rights as non-fungible tokens
- **🛥️ Vessel Registration**: Register and manage fishing vessels
- **📊 Catch Recording**: IoT-verified catch data logging
- **🔒 Quota Enforcement**: Prevent exceeding allocated catch limits
- **🔄 Quota Transfers**: Trade quotas between authorized parties
- **⚡ Real-time Monitoring**: Track quota utilization in real-time

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://docs.hiro.so/stacks/clarinet)
- [Node.js](https://nodejs.org/) (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/Decentralized-Fisheries-Quota-System.git
cd Decentralized-Fisheries-Quota-System

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## 📖 Usage Guide

### 1. Register a Vessel 🛥️

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System register-vessel 
    "VSL001" 
    "Ocean Explorer" 
    "LICENSE123")
```

### 2. Add Authorized Verifier 🔐

Only contract owner can add IoT devices or GPS systems as verifiers:

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System add-authorized-verifier 
    'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECNXJDEZ)
```

### 3. Issue Fishing Quota 📋

Contract owner issues quotas to fishing vessels:

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System issue-quota
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ; recipient
    "Tuna"                                        ; species
    u5000                                         ; max catch in kg
    "Pacific Northwest"                           ; region
    u1000000                                      ; valid until block
    "VSL001")                                     ; vessel ID
```

### 4. Record Catch Data 🎣

Authorized verifiers (IoT devices) record catches:

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System record-catch
    u1                                  ; quota ID
    "VSL001"                           ; vessel ID
    u500                               ; catch amount in kg
    "47.6062°N, 122.3321°W")          ; GPS location
```

### 5. Check Quota Status 📊

View quota utilization and remaining capacity:

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System get-quota-utilization u1)
```

### 6. Transfer Quota 🔄

Transfer quota ownership between parties:

```clarity
(contract-call? .Decentralized-Fisheries-Quota-System transfer-quota 
    u1 
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE)
```

## 🔍 Read-Only Functions

### Get Quota Information
```clarity
(contract-call? .Decentralized-Fisheries-Quota-System get-quota u1)
```

### Get Catch Records
```clarity
(contract-call? .Decentralized-Fisheries-Quota-System get-catch-record u1)
```

### Get Vessel Information
```clarity
(contract-call? .Decentralized-Fisheries-Quota-System get-vessel "VSL001")
```

### Check Contract Status
```clarity
(contract-call? .Decentralized-Fisheries-Quota-System get-contract-info)
```

## ⚠️ Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR-OWNER-ONLY | Only contract owner can perform this action |
| u101 | ERR-NOT-FOUND | Requested resource not found |
| u102 | ERR-UNAUTHORIZED | Caller not authorized for this action |
| u103 | ERR-QUOTA-EXCEEDED | Catch amount exceeds quota limit |
| u104 | ERR-INVALID-AMOUNT | Invalid amount provided |
| u105 | ERR-ALREADY-EXISTS | Resource already exists |
| u106 | ERR-INACTIVE-QUOTA | Quota is not active |
| u107 | ERR-EXPIRED-QUOTA | Quota has expired |

## 🏗️ Architecture

The system consists of three main components:

1. **📜 Quota Management**: NFT-based quota issuance and tracking
2. **🛥️ Vessel Registry**: Registration and verification of fishing vessels
3. **📊 Catch Verification**: IoT/GPS-verified catch recording system

## 🔒 Security Features

- **Multi-signature Authorization**: Only authorized verifiers can record catches
- **Quota Validation**: Automatic validation of catch limits
- **Expiration Checks**: Time-based quota validity
- **Emergency Stop**: Contract owner can pause operations if needed
- **Vessel Authentication**: Catches tied to registered vessels only

## 🧪 Testing

Run the test suite to verify contract functionality:

```bash
npm test
```

Tests cover:
- ✅ Quota issuance and management
- ✅ Catch recording and validation
- ✅ Authorization and access control
- ✅ Error handling and edge cases
- ✅ NFT transfers and ownership

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌊 Impact

- **🐟 Sustainable Fishing**: Prevents illegal overfishing through transparent quota tracking
- **⚖️ Equal Access**: Gives small fishers equal access to fishing opportunities
- **🔍 Transparency**: Immutable record of all fishing activities
- **🌍 Global Scale**: Supports international fishing quota management

---

**Built with ❤️ for sustainable oceans** 🌊

*Protecting marine ecosystems through blockchain innovation*
