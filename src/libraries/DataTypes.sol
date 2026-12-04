// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

library DataTypes {
    struct ReserveData {
        uint128 liquidityIndex;
        uint128 currentLiquidityRate;
        uint128 variableBorrowIndex;
        uint128 currentVariableBorrowRate;
        uint40 lastUpdateTimestamp;

        address aTokenAddress;
        address variableDebtTokenAddress;

        uint8 decimals;

        bool active;
        bool borrowingEnabled;
        bool frozen;
    }
}
