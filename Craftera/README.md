# Craftera Smart Contract

A comprehensive skill-based crafting token system for artisan guilds built on the Stacks blockchain. GuildForge enables decentralized guild management where artisans can earn crafting materials based on their skill levels and create masterpieces through blockchain-verified craftsmanship.

## 🎯 Overview

Craftera implements a hierarchical guild system where:
- **Guild Masters** manage the overall guild operations
- **Guild Instructors** evaluate artisan work and skill progression
- **Artisans** forge materials, create works, and advance their craft

The system uses fungible tokens (`craft-materials`) that artisans earn based on their skill levels and can use to create final works.

## 🏗️ Architecture

### Token System
- **Token Name**: GuildForge Materials
- **Symbol**: GFM  
- **Decimals**: 6
- **Type**: Fungible Token (SIP-010 compliant)

### Skill-Based Material Yield
- **Novice (0-69)**: 1x base yield
- **Skilled (70-89)**: 2x base yield  
- **Master (90-100)**: 3x base yield

## 📋 Core Features

### 🔐 Access Control
- **Guild Master**: Contract deployer with full administrative privileges
- **Guild Instructors**: Appointed evaluators who can assess artisan work
- **Artisans**: Enrolled craftspeople who can forge materials and create works

### 📊 Artisan Portfolio Tracking
Each artisan has a comprehensive portfolio including:
- Current skill mastery level (0-100)
- Total number of creations
- Count of verified masterpieces
- Last evaluation block height

### 🎖️ Achievement System
- Track forged materials per artisan
- Prevent duplicate material forging
- Maintain guild-wide statistics

## 🚀 Getting Started

### Prerequisites
- Stacks blockchain testnet/mainnet access
- Clarity development environment
- STX tokens for transaction fees

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deployer automatically becomes the Guild Master
3. Configure initial parameters (mastery requirements, base yields)

## 📖 Function Reference

### Administrative Functions (Guild Master Only)

#### `enroll-artisan`
```clarity
(enroll-artisan (craftsman principal) (starting-skill uint))
```
Enrolls a new artisan in the guild with an initial skill level.

**Parameters:**
- `craftsman`: Principal address of the new artisan
- `starting-skill`: Initial skill level (0-100)

**Returns:** `(ok true)` on success

#### `appoint-instructor`
```clarity
(appoint-instructor (instructor principal))
```
Grants instructor privileges to an artisan.

#### `dismiss-instructor`
```clarity
(dismiss-instructor (instructor principal))
```
Removes instructor privileges from an artisan.

#### `set-mastery-requirement`
```clarity
(set-mastery-requirement (new-minimum uint))
```
Sets the minimum skill level required to forge materials.

#### `set-material-yield`
```clarity
(set-material-yield (new-yield uint))
```
Sets the base amount of materials earned per forging session.

### Instructor Functions

#### `evaluate-craftsmanship`
```clarity
(evaluate-craftsmanship (artisan principal) (new-skill-level uint) (is-masterpiece bool))
```
Evaluates an artisan's work and updates their skill level.

**Parameters:**
- `artisan`: The artisan being evaluated
- `new-skill-level`: Updated skill level (0-100)
- `is-masterpiece`: Whether the work qualifies as a masterpiece

### Artisan Functions

#### `forge-materials`
```clarity
(forge-materials)
```
Mints crafting materials based on the artisan's current skill level.

**Requirements:**
- Artisan must be enrolled
- Skill level must meet minimum mastery requirement
- Cannot have already forged materials (one-time action per artisan)

#### `trade-materials`
```clarity
(trade-materials (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
```
Transfers materials between artisans.

#### `consume-materials`
```clarity
(consume-materials (amount uint))
```
Burns materials to create final works (removes from circulation).

### Read-Only Functions

#### Portfolio & Status Queries
- `get-skill-level (artisan principal)`: Get artisan's current skill level
- `get-craftsman-portfolio (artisan principal)`: Get complete artisan portfolio
- `get-crafting-achievements (artisan principal)`: Get materials forged by artisan
- `get-material-balance (artisan principal)`: Get current material token balance
- `is-instructor (artisan principal)`: Check if artisan has instructor privileges

#### System Statistics
- `get-total-materials-forged`: Total materials minted across all artisans
- `get-mastery-requirement`: Current minimum skill level for forging
- `get-base-yield`: Base material yield amount

#### Token Information
- `get-name`: Token name
- `get-symbol`: Token symbol  
- `get-decimals`: Token decimal places
- `get-token-uri`: Metadata URI

## 🎮 Usage Examples

### Setting Up a New Guild

1. **Deploy Contract** (You become Guild Master)
2. **Configure Guild Parameters**:
   ```clarity
   ;; Set minimum skill level to forge materials
   (contract-call? .guildforge set-mastery-requirement u60)
   
   ;; Set base material yield
   (contract-call? .guildforge set-material-yield u100)
   ```

3. **Enroll Artisans**:
   ```clarity
   ;; Enroll a novice blacksmith
   (contract-call? .guildforge enroll-artisan 'SP1ABC...DEF u25)
   
   ;; Enroll an experienced carpenter
   (contract-call? .guildforge enroll-artisan 'SP2GHI...JKL u75)
   ```

4. **Appoint Instructors**:
   ```clarity
   ;; Make master craftsman an instructor
   (contract-call? .guildforge appoint-instructor 'SP3MNO...PQR)
   ```

### Artisan Workflow

1. **Check Skill Level**:
   ```clarity
   (contract-call? .guildforge get-skill-level 'SP1ABC...DEF)
   ;; Returns: (some u25)
   ```

2. **Forge Materials** (when skill >= minimum):
   ```clarity
   (contract-call? .guildforge forge-materials)
   ;; Mints materials based on skill level
   ```

3. **Create Final Work**:
   ```clarity
   ;; Consume 50 materials for creation
   (contract-call? .guildforge consume-materials u50)
   ```

### Instructor Evaluation

```clarity
;; Evaluate artisan work and award skill increase
(contract-call? .guildforge evaluate-craftsmanship 
  'SP1ABC...DEF  ;; artisan
  u35            ;; new skill level
  true           ;; is masterpiece
)
```

## ⚠️ Error Codes

- `u300`: Master permission required
- `u301`: Insufficient skill level
- `u302`: Materials already forged
- `u303`: Invalid crafting level
- `u304`: Artisan not enrolled
- `u305`: Mastery requirement unmet

## 🔒 Security Features

- **Role-based access control** with distinct permissions
- **One-time material forging** prevents exploitation
- **Skill level validation** ensures realistic progression
- **Portfolio tracking** provides audit trail
- **Guild master oversight** of all critical functions

## 🛣️ Roadmap

- [ ] Multi-guild federation support
- [ ] NFT integration for masterpiece certificates
- [ ] Seasonal competitions and rewards
- [ ] Cross-guild material trading marketplace
- [ ] Apprenticeship programs with mentorship tracking

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request