// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MicroTransferResponseTrap {
    
    address public owner;
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can execute");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function receiveResponse(bool trapTriggered, bytes memory responseData) external onlyOwner returns (address, uint256, uint256, string memory, uint256, bool) {
        (
            address wallet,
            uint256 microCount,
            uint256 totalAmt,
            string memory status
        ) = abi.decode(responseData, (address, uint256, uint256, string));
        
        uint256 detectionTime = block.timestamp;
        bool isSuspicious = trapTriggered;
        
        return (
            wallet,
            microCount,
            totalAmt,
            status,
            detectionTime,
            isSuspicious
        );
    }
}