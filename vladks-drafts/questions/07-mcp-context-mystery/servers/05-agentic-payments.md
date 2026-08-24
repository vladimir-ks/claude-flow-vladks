# agentic-payments MCP Server Analysis

**Server**: agentic-payments
**Version**: Latest
**Status**: 💰 Blockchain Payments
**Tools**: 10 tools
**Token Cost**: ~6.6k tokens (3.3% of context)
**API Dependency**: ⚠️ Blockchain/crypto required

---

## 🎯 Purpose

`agentic-payments` provides blockchain-based payment infrastructure for agent-to-agent micropayments and automated financial transactions.

**Primary Use Cases**:
- Agent-to-agent payment mandates
- Cryptographic identity for agents
- Multi-agent payment consensus
- Blockchain-based agent economics

**Key Characteristic**: VERY specialized use case (blockchain/Web3)

---

## 📦 Tools (10 tools)

### 1. Payment Mandate Management (5 tools) 💳
**Criticality**: VERY LOW (niche)
**API Required**: YES (blockchain node)

**Tools**:
- `create_active_mandate` - Create active payment mandate
- `create_intent_mandate` - Create intent-based payment mandate
- `create_cart_mandate` - Create shopping cart mandate
- `revoke_mandate` - Revoke payment mandate
- `get_mandate_info` - Get mandate information

**Purpose**: Create and manage automated payment permissions between agents

---

### 2. Cryptographic Operations (3 tools) 🔐
**Criticality**: VERY LOW (niche)
**API Required**: YES

**Tools**:
- `sign_mandate` - Cryptographically sign payment mandates
- `verify_mandate` - Verify mandate signatures
- `generate_agent_identity` - Generate cryptographic identity for agents

**Purpose**: Secure payment authorization and agent identity

---

### 3. Consensus & Revocation (2 tools) ⚖️
**Criticality**: VERY LOW (niche)
**API Required**: YES

**Tools**:
- `verify_consensus` - Verify multi-agent payment consensus
- `list_revocations` - List revoked payment mandates

**Purpose**: Multi-agent payment agreement and revocation tracking

---

## 🔗 Dependencies

### Blockchain Requirements

**ALL 10 tools require**:
- Blockchain node access (Ethereum, Polygon, or similar)
- Wallet/private key for transactions
- Gas fees for on-chain operations
- Agent payment protocol implementation

### Use Case Requirements
- Multiple agents with economic interactions
- Payment scenarios between agents
- Blockchain infrastructure
- Crypto/Web3 knowledge

---

## 🚦 Enable/Disable Decision Matrix

### Always Disable If:
- ❌ Not using blockchain/Web3
- ❌ No agent-to-agent payments
- ❌ No crypto infrastructure
- ❌ Traditional payment methods
- ❌ Offline work
- ❌ No gas fees budget

### Maybe Enable If:
- ✅ Building agent marketplace
- ✅ Agent-to-agent micropayments
- ✅ Blockchain-based agent economics
- ✅ Research in autonomous agent payments

### Recommended Default: **DISABLED**
**Reason**: Extremely specialized, blockchain dependency, gas costs

---

## 💡 Tool-Level Control Analysis

### Can These Tools Be Selectively Disabled?

**Current Architecture**: ALL or NOTHING (10 tools)

**Granular Control** (if implemented):

#### Group 1: Mandate Management (Core if using payments)
- Create/revoke/info tools
- **Savings if disabled**: ~3.5k tokens

#### Group 2: Cryptographic Operations (Core if using payments)
- Sign/verify/identity tools
- **Savings if disabled**: ~2k tokens

#### Group 3: Consensus & Revocation (Advanced)
- Multi-agent consensus
- **Savings if disabled**: ~1.1k tokens

**Recommendation**: All or nothing - if using agent payments, need all tools

---

## 📊 Profile Recommendations

### Profile 1: Disabled (RECOMMENDED DEFAULT)
**Enabled**: None
**Disabled**: All agentic-payments tools
**Reason**: Specialized blockchain use case
**Savings**: ~6.6k tokens (100%)

**Use for**: 99% of users

---

### Profile 2: Agent Payments Enabled - ~10 tools, ~6.6k tokens
**Enable**: ALL tools

**Use for**:
- Agent marketplaces
- Autonomous agent economics
- Blockchain-based agent systems
- Research in agent payments

**Requirements**:
- Blockchain node
- Wallet setup
- Gas fees budget
- Agent payment protocol understanding

---

## 🎯 Optimization Analysis

### Usage Reality

**Percentage of users who need this**: <1%

**Typical user**: DOES NOT need agent payments
**Blockchain researcher**: DOES need agent payments

### Token Waste Analysis

**For 99% of users**:
- Loaded: 10 tools, 6.6k tokens
- Used: 0 tools
- **Waste**: 6.6k tokens (100%)

**For blockchain users (<1%)**:
- Loaded: 10 tools, 6.6k tokens
- Used: All 10 tools
- **Waste**: 0 tokens

---

## 🛠️ Implementation Notes

### Auto-Discovery Issue

**Why is this loading?**

Likely causes:
1. Global npm package: `npm list -g agentic-payments`
2. Project dependency in `package.json`
3. Auto-discovered from `.roo/mcp.json`

**To disable**:

```bash
# Check if globally installed
npm list -g agentic-payments

# Remove if found
npm uninstall -g agentic-payments

# Verify settings.json
# Should NOT include "agentic-payments"
```

**Settings**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
  // Note: "agentic-payments" NOT listed
}
```

---

## 💰 Cost Analysis

### Blockchain Costs

| Operation | Gas Cost (Est.) | USD Cost (Est.) |
|-----------|-----------------|-----------------|
| Create Mandate | ~50,000 gas | $0.50-$5.00 |
| Sign Mandate | Off-chain | $0.00 |
| Verify Consensus | ~30,000 gas | $0.30-$3.00 |
| Revoke Mandate | ~40,000 gas | $0.40-$4.00 |

**Note**: Costs vary by network (Ethereum mainnet vs. L2/polygon)

**Recommendation**: Disable to avoid accidental blockchain transactions

---

## 📋 Conclusion

**agentic-payments is HIGHLY SPECIALIZED** - blockchain-based agent payments for niche use cases only.

**Key Insights**:
1. **10 tools, 6.6k tokens** - moderate cost
2. **<1% use case** - agent-to-agent payments
3. **Blockchain dependency** - requires infrastructure & gas fees
4. **No mainstream need** - traditional payments or no payments

**Recommendations**:

**For 99% of users**: **DISABLE completely**
- **Savings**: 6.6k tokens (100% of agentic-payments)
- **Impact**: None (not needed)
- **Benefit**: Avoid accidental blockchain transactions

**For blockchain researchers**: Enable only when needed
- Create "blockchain" profile
- Enable agentic-payments
- Understand gas costs

**Default profile**: **DISABLED**

---

## 🎯 Quick Decision Guide

**Do you need agentic-payments?**

Answer these questions:
1. Are you building agent-to-agent payment systems? **NO** → Disable
2. Do you have blockchain infrastructure set up? **NO** → Disable
3. Do you understand gas fees and crypto wallets? **NO** → Disable
4. Is your use case specifically agent economics? **NO** → Disable

If ALL answers are **YES** → Enable
If ANY answer is **NO** → **DISABLE**

---

**Last Updated**: 2025-10-08
**Analysis Status**: ✅ Complete
**Recommendation**: ⛔ DISABLE BY DEFAULT (specialized use case)
