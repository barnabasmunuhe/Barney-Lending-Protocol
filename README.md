# Barney Lending Protocol (BLP)

**An independently designed DeFi lending protocol built with Solidity and Foundry, informed by the architecture and engineering principles of Aave V3.**

BLP explores the engineering behind decentralized lending markets, including reserve management, liquidity accounting, interest accrual, variable debt, collateral risk and liquidation mechanisms.

The objective is not to clone Aave. It is to understand the architectural decisions behind established lending protocols and independently design, implement and test their fundamental mechanisms.

## Project Objectives

- Design and implement a modular DeFi lending protocol.
- Understand reserve-level and user-level accounting.
- Implement scaled balances and interest-bearing indexes.
- Develop lending, borrowing and repayment mechanisms.
- Understand collateral valuation and liquidation mathematics.
- Apply security-focused engineering and invariant-driven testing.
- Evaluate architectural trade-offs and justify implementation decisions.

## Engineering Principles

- **Understand before implementing:** Investigate the mechanism before writing code.
- **Design before coding:** Establish responsibilities and data flow before implementation.
- **Independent architecture:** Do not blindly reproduce Aave's implementation.
- **Mathematical correctness:** Understand the financial calculations behind each mechanism.
- **Invariant-driven testing:** Test accounting properties, not just expected execution paths.
- **Security-first reasoning:** Identify attack surfaces, assumptions and failure modes.
- **Engineering accountability:** Every significant architectural decision must have a defensible reason.

## Technology Stack

- Solidity
- Foundry
- Ethereum Virtual Machine (EVM)
- Git and GitHub

---

# Architecture & Design Decisions

## 1. Reserve Architecture

A reserve is the protocol's accounting and configuration unit for managing a particular supported asset.

Each supported asset maintains independent reserve state. For example, USDC and WETH have separate liquidity, debt, interest accounting and reserve configuration.

A reserve is not necessarily a separate contract. The LendingPool manages multiple reserves.

### 1.1 Reserve Data Model

BLP separates shared data structures from the logic that operates on them.

| Component | Responsibility |
|---|---|
| `DataTypes.sol` | Defines shared protocol data structures. |
| `ReserveLogic.sol` | Handles reserve accounting and index updates. |
| `LendingPool.sol` | Coordinates user-facing lending operations. |

The initial reserve structure is `ReserveData`.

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

The underlying asset address identifies the reserve through the LendingPool's mapping:

```solidity
mapping(address asset => DataTypes.ReserveData) internal reserves;
```

This avoids unnecessarily duplicating the underlying asset address inside `ReserveData`.

### 1.2 Scaled Balances and Interest Accrual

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

A scaled balance represents the underlying accounting quantity before applying the relevant reserve index.

The current balance reflects accrued interest through that index.

### 1.3 Aggregate Reserve Accounting

BLP must expose two important reserve-level metrics:

- `totalSupplied`: current aggregate supplier claims, including accrued interest.
- `totalBorrowed`: current aggregate variable debt, including accrued interest.

The initial design derives these values rather than independently maintaining duplicate current totals inside `ReserveData`.

```text
Total Supplied =
    aToken Aggregate Scaled Supply × Liquidity Index / RAY
```

```text
Total Borrowed =
    Variable Debt Aggregate Scaled Supply × Variable Borrow Index / RAY
```

The aToken and VariableDebtToken are intended to be the authoritative sources of their respective aggregate scaled balances.

This avoids duplicated accounting state that could become inconsistent when reserve indexes change.

**Important distinction:** Aggregate supplier claims are not necessarily equal to immediately available underlying liquidity. Some supplied assets may already have been borrowed.

### 1.4 Reserve Indexes and Lazy Accounting

Reserve indexes allow interest to accrue without iterating through every supplier or borrower.

Instead of updating every user's balance:

1. The reserve index is updated.
2. Individual scaled balances remain unchanged.
3. Current balances are calculated using the relevant index.

This is a form of lazy accounting.

Stored indexes are updated during relevant reserve operations. View functions can calculate projected current indexes without writing to storage.

### 1.5 Component Responsibilities

| Component | Responsibility |
|---|---|
| `LendingPool` | Coordinates supply, withdrawal, borrowing and repayment. |
| `DataTypes` | Defines shared protocol data structures. |
| `ReserveLogic` | Handles reserve state and index updates. |
| `aToken` | Represents supplier claims. |
| `VariableDebtToken` | Represents borrower obligations. |

Interest-rate models, oracle configuration, collateral risk parameters, supply caps and borrow caps will be designed as their respective components are developed.

---

# Implementation Roadmap

## Tier 1 — Core Lending Engine

The foundation of the protocol.

1. Reserve management
2. Supply and withdrawal
3. aToken accounting
4. Borrowing and repayment
5. Variable debt accounting
6. Interest-rate models
7. Liquidity and borrow indexes

## Tier 2 — Risk Engine

The mechanisms responsible for managing collateral and borrower solvency.

1. Collateral valuation
2. Loan-to-Value (LTV)
3. Liquidation threshold
4. Health Factor
5. Liquidation eligibility
6. Liquidation mathematics
7. Liquidation execution

## Tier 3 — Advanced Financial Primitives

1. Flash loans
2. Atomic execution
3. Flash loan repayment
4. Leverage and position composition

## Tier 4 — Additional Protocol Architecture

- E-Mode
- Isolation Mode
- Siloed borrowing
- Governance and reserve configuration
- Advanced liquidation optimizations

This roadmap prioritizes the mechanisms that provide the greatest architectural value. BLP does not aim to reproduce every Aave V3 feature.

---

# Testing & Security

Testing is a core part of the engineering process.

The testing strategy includes:

- **Unit tests:** Verify individual functions and mechanisms.
- **Integration tests:** Verify interactions between protocol components.
- **Fuzz tests:** Explore unexpected inputs and edge cases.
- **Invariant tests:** Verify protocol-wide accounting and state properties.
- **Security analysis:** Examine attack surfaces, access control, external interactions and failure modes.

Passing tests does not automatically make a protocol production-ready.

Production deployment would require independent security, economic and operational assessments.

---

# Development Status

**Current milestone: Reserve Architecture**

- [x] Repository initialized.
- [x] Foundry environment configured.
- [x] Initial reserve data model designed.
- [ ] `DataTypes.sol` implementation committed.
- [ ] Reserve accounting design finalized.
- [ ] `ReserveLogic.sol` implemented.
- [ ] Reserve accounting unit tests completed.

**Current focus:** Establish correct reserve accounting and interest-index behavior before implementing user-facing lending operations.

---

## Project Philosophy

BLP is an exercise in independent protocol engineering.

The objective is to understand how lending systems work from first principles, implement their fundamental mechanisms, investigate their security properties and defend the architectural decisions behind them.

**Understand the system. Design the architecture. Implement the mechanisms. Test the invariants.**
