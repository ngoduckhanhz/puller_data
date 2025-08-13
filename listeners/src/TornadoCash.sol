// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-generated/Generated.sol";

contract TornadoCashListener is
    TornadoCash$OnDepositEvent,
    TornadoCash$OnWithdrawalEvent
{
    event TornadoDeposit(
        uint64 chainId,
        bytes32 transactionHash,
        uint64 blockNumber,
        uint64 blockTimestamp,
        address txnOriginator,
        address contractAddress,
        bytes32 commitment,
        uint32 leafIndex,
        uint256 timestamp,
        uint256 amount,
        string currency,
        string denomination,
        string protocol
    );

    event TornadoWithdrawal(
        uint64 chainId,
        bytes32 transactionHash,
        uint64 blockNumber,
        uint64 blockTimestamp,
        address txnOriginator,
        address contractAddress,
        address to,
        bytes32 nullifierHash,
        address relayer,
        uint256 fee,
        uint256 amount,
        string currency,
        string denomination,
        string protocol
    );

    // TornadoCash.sol
    function onDepositEvent(
        EventContext memory ctx,
        TornadoCash$DepositEventParams memory params
    ) external override {
        emit TornadoDeposit(
            uint64(block.chainid),
            ctx.txn.hash(),
            uint64(block.number),
            uint64(block.timestamp),
            tx.origin,
            ctx.txn.call.callee(),
            params.commitment,
            params.leafIndex,
            params.timestamp,
            getDepositAmount(ctx.txn.call.callee()),
            getCurrency(ctx.txn.call.callee()),
            getDenomination(ctx.txn.call.callee()),
            "TornadoCash"
        );
    }

    // Sửa tất cả address thành checksum đúng

    function onWithdrawalEvent(
        EventContext memory ctx,
        TornadoCash$WithdrawalEventParams memory params
    ) external override {
        emit TornadoWithdrawal(
            uint64(block.chainid),
            ctx.txn.hash(),
            uint64(block.number),
            uint64(block.timestamp),
            tx.origin,
            ctx.txn.call.callee(),
            params.to,
            params.nullifierHash,
            params.relayer,
            params.fee,
            getDepositAmount(ctx.txn.call.callee()),
            getCurrency(ctx.txn.call.callee()),
            getDenomination(ctx.txn.call.callee()),
            "TornadoCash"
        );
    }

    function getDepositAmount(
        address contractAddress
    ) internal pure returns (uint256) {
        // ETH Tornado contracts
        if (contractAddress == 0x47CE0C6eD5B0Ce3d3A51fdb1C52DC66a7c3c2936)
            return 0.1 ether;
        if (contractAddress == 0x910Cbd523D972eb0a6f4cAe4618aD62622b39DbF)
            return 1 ether;
        if (contractAddress == 0xA160cdAB225685dA1d56aa342Ad8841c3b53f291)
            return 10 ether;
        if (contractAddress == 0xFD8610d20aA15b7B2E3Be39B396a1bC3516c7144)
            return 100 ether;

        // DAI Tornado contracts
        if (contractAddress == 0xD4B88Df4D29F5CedD6857912842cff3b20C8Cfa3)
            return 100 * 10 ** 18;
        if (contractAddress == 0x07687e702b410Fa43f4cB4Af7FA097918ffD2730)
            return 10000 * 10 ** 18;
        if (contractAddress == 0x23773E65ed146A459791799d01336DB287f25334)
            return 100000 * 10 ** 18;

        // USDC Tornado contracts
        if (contractAddress == 0xd96f2B1c14Db8458374d9Aca76E26c3D18364307)
            return 100 * 10 ** 6;
        if (contractAddress == 0x4736dCf1b7A3d580672CcE6E7c65cd5cc9cFBa9D)
            return 1000 * 10 ** 6;

        return 0;
    }

    function getCurrency(
        address contractAddress
    ) internal pure returns (string memory) {
        // ETH contracts
        if (
            contractAddress == 0x47CE0C6eD5B0Ce3d3A51fdb1C52DC66a7c3c2936 ||
            contractAddress == 0x910Cbd523D972eb0a6f4cAe4618aD62622b39DbF ||
            contractAddress == 0xA160cdAB225685dA1d56aa342Ad8841c3b53f291 ||
            contractAddress == 0xFD8610d20aA15b7B2E3Be39B396a1bC3516c7144
        ) {
            return "ETH";
        }

        // DAI contracts
        if (
            contractAddress == 0xD4B88Df4D29F5CedD6857912842cff3b20C8Cfa3 ||
            contractAddress == 0x07687e702b410Fa43f4cB4Af7FA097918ffD2730 ||
            contractAddress == 0x23773E65ed146A459791799d01336DB287f25334
        ) {
            return "DAI";
        }

        // USDC contracts
        if (
            contractAddress == 0xd96f2B1c14Db8458374d9Aca76E26c3D18364307 ||
            contractAddress == 0x4736dCf1b7A3d580672CcE6E7c65cd5cc9cFBa9D
        ) {
            return "USDC";
        }

        return "UNKNOWN";
    }

    function getDenomination(
        address contractAddress
    ) internal pure returns (string memory) {
        if (contractAddress == 0x47CE0C6eD5B0Ce3d3A51fdb1C52DC66a7c3c2936)
            return "0.1";
        if (contractAddress == 0x910Cbd523D972eb0a6f4cAe4618aD62622b39DbF)
            return "1";
        if (contractAddress == 0xA160cdAB225685dA1d56aa342Ad8841c3b53f291)
            return "10";
        if (contractAddress == 0xFD8610d20aA15b7B2E3Be39B396a1bC3516c7144)
            return "100";

        if (contractAddress == 0xD4B88Df4D29F5CedD6857912842cff3b20C8Cfa3)
            return "100";
        if (contractAddress == 0x07687e702b410Fa43f4cB4Af7FA097918ffD2730)
            return "10000";
        if (contractAddress == 0x23773E65ed146A459791799d01336DB287f25334)
            return "100000";
        if (contractAddress == 0xd96f2B1c14Db8458374d9Aca76E26c3D18364307)
            return "100";
        if (contractAddress == 0x4736dCf1b7A3d580672CcE6E7c65cd5cc9cFBa9D)
            return "1000";

        return "0";
    }
}
