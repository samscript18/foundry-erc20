// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {AuraToken} from "src/AuraToken.sol";

contract DeployAuraToken is Script {
    uint256 public constant INITAL_SUPPLY = 1000 ether;

    function run() external returns (AuraToken) {
        vm.startBroadcast();
        AuraToken auraToken = new AuraToken(INITAL_SUPPLY);
        vm.stopBroadcast();
        return auraToken;
    }
}
