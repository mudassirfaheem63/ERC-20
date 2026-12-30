// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

contract PKRT is ERC20, Ownable, ERC20Permit {
    constructor(address initialOwner)
        ERC20("Pakistani Rupee Token", "PKRT")
        Ownable(initialOwner)
        ERC20Permit("Pakistani Rupee Token")
    {}

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}
