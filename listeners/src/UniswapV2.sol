// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-generated/Generated.sol";
import "./types/DexTrades.sol";
import "./utils/ERC20Metadata.sol";
import "./DexUtils.sol";
import "./interfaces/Uniswap/UniswapInterfaces.sol";
import "./interfaces/IDexListener.sol";

contract UniswapV2Listener is
    UniswapV2Pair$OnSwapEvent,
    DexUtils,
    IDexListener
{
    event UniswapV2Swap(
        uint64 chainId,
        bytes32 transactionHash,
        uint64 blockNumber,
        uint64 blockTimestamp,
        address txnOriginator,
        address liquidityPool,
        address recipient,
        string dex,
        address fromToken,
        uint256 fromTokenAmt,
        string fromTokenName,
        string fromTokenSymbol,
        uint8 fromTokenDecimals,
        address toToken,
        uint256 toTokenAmt,
        string toTokenName,
        string toTokenSymbol,
        uint8 toTokenDecimals
    );

    function onSwapEvent(
        EventContext memory ctx,
        UniswapV2Pair$SwapEventParams memory inputs
    ) external override {
        (address token0, address token1) = DexUtils.getUniswapV2PairMetadata(
            ctx.txn.call.callee()
        );
        (
            string memory token0Name,
            string memory token0Symbol,
            uint256 token0Decimals
        ) = getMetadata(token0);
        (
            string memory token1Name,
            string memory token1Symbol,
            uint256 token1Decimals
        ) = getMetadata(token1);

        DexTradeData memory trade;
        address factory = IUniswapV2Pair(ctx.txn.call.callee()).factory();
        if (factory == DexUtils.getUniswapV2Factory()) {
            trade.dex = "UniswapV2";
        }

        bool zfo = (inputs.amount0In > 0);
        if (zfo) {
            trade.fromToken = token0;
            trade.fromTokenAmt = inputs.amount0In;
            trade.fromTokenName = token0Name;
            trade.fromTokenSymbol = token0Symbol;
            trade.fromTokenDecimals = uint8(token0Decimals);
            trade.toToken = token1;
            trade.toTokenAmt = inputs.amount1Out;
            trade.toTokenName = token1Name;
            trade.toTokenSymbol = token1Symbol;
            trade.toTokenDecimals = uint8(token1Decimals);
        } else {
            trade.fromToken = token1;
            trade.fromTokenAmt = inputs.amount1In;
            trade.fromTokenName = token1Name;
            trade.fromTokenSymbol = token1Symbol;
            trade.fromTokenDecimals = uint8(token1Decimals);
            trade.toToken = token0;
            trade.toTokenAmt = inputs.amount0Out;
            trade.toTokenName = token0Name;
            trade.toTokenSymbol = token0Symbol;
            trade.toTokenDecimals = uint8(token0Decimals);
        }

        trade.chainId = uint64(block.chainid);
        trade.blockNumber = uint64(block.number);
        trade.blockTimestamp = uint64(block.timestamp);
        trade.transactionHash = ctx.txn.hash();
        trade.txnOriginator = tx.origin;
        trade.recipient = inputs.to;
        trade.liquidityPool = ctx.txn.call.callee();

        emit DexTrade(trade);
        emit UniswapV2Swap(
            trade.chainId,
            trade.transactionHash,
            uint64(trade.blockNumber), // ép kiểu
            uint64(trade.blockTimestamp), // ép kiểu
            trade.txnOriginator,
            trade.liquidityPool,
            trade.recipient,
            trade.dex,
            trade.fromToken,
            trade.fromTokenAmt,
            trade.fromTokenName,
            trade.fromTokenSymbol,
            trade.fromTokenDecimals,
            trade.toToken,
            trade.toTokenAmt,
            trade.toTokenName,
            trade.toTokenSymbol,
            trade.toTokenDecimals
        );
    }
}
