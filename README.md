# Barney Lending Protocol (BLP)

An architecture-first DeFi lending protocol inspired by Aave V3.

## Mission

Understand how Aave V3 works under the hood and independently design and implement a lending protocol using its most important lending, accounting and risk-management mechanisms.

**Our objective is not to clone Aave. It is to understand its engineering decisions and build our own protocol with sound architectural reasoning.**

## Engineering Philosophy

- Understand before implementing.
- Design before coding.
- Never blindly copy Aave.
- Understand the mathematics behind every mechanism.
- Test protocol invariants, not just happy paths.
- Identify vulnerabilities and failure modes.
- Defend architectural decisions.

## Development Stack

- Solidity
- Foundry
- Git & GitHub

---

# Architecture & Design Decisions

## 1. Reserve Architecture

A reserve is the protocol's accounting and configuration unit for managing a particular supported asset.

Each supported asset has its own reserve state. For example, USDC and WETH have independent reserve configurations, liquidity, debt and interest accounting.

A reserve is not necessarily a separate contract. The LendingPool manages multiple reserves.

### 1.1 Reserve Data Model

BLP separates shared data structures from the logic that operates on them.

| Component | Responsibility |
|---|---|
| `DataTypes.sol` | Defines shared protocol data structures. |
| `ReserveLogic.sol` | Handles reserve accounting and index updates. |
| `LendingPool.sol` | Coordinates user-facing lending operations. |

The initial reserve structure is `ReserveData`.

It contains:

| Field | Type | Responsibility |
|---|---|---|
| `liquidityIndex` | `uint128` | Tracks supplier claim growth. |
| `currentLiquidityRate` | `uint128` | Current supplier interest rate. |
| `variableBorrowIndex` | `uint128` | Tracks variable debt growth. |
| `currentVariableBorrowRate` | `uint128` | Current variable borrowing rate. |
| `lastUpdateTimestamp` | `uint40` | Last reserve accounting update. |
| `aTokenAddress` | `address` | Supplier claim token address. |
| `variableDebtTokenAddress` | `address` | Variable debt token address. |
| `decimals` | `uint8` | Underlying asset decimal precision. |
| `active` | `bool` | Whether the reserve is active. |
| `borrowingEnabled` | `bool` | Whether borrowing is enabled. |
| `frozen` | `bool` | Whether new supply and borrowing activity is restricted. |

Both indexes initialize to `1e27` (RAY).

The underlying asset address is used as the key in the LendingPool's reserve mapping:

```solidity
mapping(address asset => DataTypes.ReserveData) internal reserves;
```

This avoids unnecessarily duplicating the underlying asset address inside `ReserveData`.

### 1.2 Scaled Balances and Current Claims

BLP uses scaled balances and reserve indexes to account for accrued interest without continuously updating every user's balance.

**Supplier accounting**

```text
Current Supplier Claim =
    Scaled Supplier Balance × Liquidity Index / RAY
```

**Variable debt accounting**

```text
Current Variable Debt =
    Scaled Variable Debt × Variable Borrow Index / RAY
```

Where:

```solidity
RAY = 1e27;
```

The scaled balance is the accounting balance before applying accrued interest through the index.

The current balance includes the interest reflected by the index.

### 1.3 Aggregate Reserve Accounting

BLP must expose two important reserve-level metrics:

- `totalSupplied`: current aggregate supplier claims, including accrued interest.
- `totalBorrowed`: current aggregate variable debt, including accrued interest.

We will derive these values rather than independently maintaining duplicate current totals inside `ReserveData`.

The initial accounting model is:

```text
Total Supplied =
    aToken Aggregate Scaled Supply × Liquidity Index / RAY
```

```text
Total Borrowed =
    Variable Debt Aggregate Scaled Supply × Variable Borrow Index / RAY
```

The aToken and VariableDebtToken will be the authoritative sources of their respective aggregate scaled balances.

This design avoids duplicated accounting state that could become inconsistent when reserve indexes change.

**Important distinction:** Total supplier claims are not necessarily equal to immediately available underlying liquidity. Some supplied assets may already have been borrowed.

### 1.4 Why Reserve Indexes?

Reserve indexes allow interest to accrue without iterating through every supplier or borrower.

Instead of updating every user's balance:

1. The reserve index is updated.
2. Individual scaled balances remain unchanged.
3. Current balances are calculated using the relevant index.

This is a form of lazy accounting.

The stored index may be updated when a relevant reserve operation occurs. A view can calculate a projected current index without writing to storage.

### 1.5 Reserve Component Responsibilities

| Component | Responsibility |
|---|---|
| LendingPool | Coordinates supply, withdraw, borrow and repay. |
| DataTypes | Defines shared data structures. |
| ReserveLogic | Handles reserve state and index updates. |
| aToken | Represents supplier claims. |
| VariableDebtToken | Represents borrower obligations. |

Risk parameters, interest-rate models, oracle configuration, supply caps and borrow caps will be designed as their respective components are developed.

---

# Implementation Priorities

## Tier 1 — Core Lending Engine

1. Reserve management
2. Supply and withdrawal
3. aToken accounting
4. Borrowing and repayment
5. Variable debt accounting
6. Interest rate models
7. Liquidity and borrow indexes

## Tier 2 — Risk Engine

1. Collateral valuation
2. Loan-to-Value (LTV)
3. Liquidation threshold
4. Health Factor
5. Liquidation eligibility
6. Liquidation mathematics
7. Liquidation execution

## Tier 3 — Advanced Primitives

1. Flash loans
2. Atomic execution
3. Flash loan repayment
4. Leverage and position composition

## Tier 4 — Additional Architecture

- E-Mode
- Isolation Mode
- Siloed borrowing
- Governance and reserve configuration
- Advanced liquidation optimizations

---

# Testing & Security

Testing will cover:

- Unit tests for individual mechanisms.
- Integration tests for interactions between components.
- Fuzz tests for unexpected inputs and edge cases.
- Invariant tests for protocol-wide accounting properties.
- Security reviews of attack surfaces, access control and failure modes.

Passing tests does not automatically make the protocol production-ready. Production deployment requires independent security, economic and operational assessments.

---

# Current Development Milestone

**Milestone 01 — Reserve Architecture**

- [x] Repository initialized.
- [x] Foundry environment configured.
- [x] Reserve data model designed.
- [ ] `DataTypes.sol` implementation committed.
- [ ] Reserve accounting design finalized.
- [ ] `ReserveLogic.sol` implemented.
- [ ] Reserve accounting unit tests completed.

**Current focus:** Establish correct reserve accounting before implementing user-facing lending operations.