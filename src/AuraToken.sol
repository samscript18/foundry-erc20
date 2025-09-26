// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract AuraToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("Aura Token", "AURA") {
        _mint(msg.sender, initialSupply);
    }
}
