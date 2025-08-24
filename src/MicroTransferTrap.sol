// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

contract MicroTransferTrap is ITrap {
    
    constructor() {}
    
    function collect() external view returns (bytes memory) {
        return abi.encode(
            msg.sender,
            block.timestamp
        );
    }
    
    function shouldRespond(bytes[] calldata data) external pure returns (bool, bytes memory) {
        if (data.length < 2) {
            return (false, abi.encode(address(0), uint256(0), uint256(0), "No data provided"));
        }
        
        uint256 microTransferCount = 0;
        uint256 totalTransferAmount = 0;
        uint256 timeWindow = 300;
        uint256 microTransferThreshold = 0.01 ether;
        uint256 maxAllowedMicroTransfers = 10;
        
        (address walletAddr, uint256 startTime) = abi.decode(data[0], (address, uint256));
        
        for (uint256 i = 1; i < data.length; i++) {
            (
                address to,
                uint256 amount,
                uint256 timestamp
            ) = abi.decode(data[i], (address, uint256, uint256));
            
            if (to == walletAddr && (startTime - timestamp) <= timeWindow) {
                if (amount > 0 && amount <= microTransferThreshold) {
                    microTransferCount++;
                    totalTransferAmount += amount;
                }
            }
        }
        
        bool trapTriggered = microTransferCount > maxAllowedMicroTransfers;
        
        bytes memory responseData = abi.encode(
            walletAddr,
            microTransferCount,
            totalTransferAmount,
            trapTriggered ? "SUSPICIOUS: High frequency micro-transfers detected" : "NORMAL: Transfer pattern acceptable"
        );
        
        return (trapTriggered, responseData);
    }
}