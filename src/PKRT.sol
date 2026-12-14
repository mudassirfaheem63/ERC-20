
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

contract PKRT is ERC20, ERC20Burnable, ERC20Pausable, AccessControl {

    // =========================
    // ROLES
    // =========================

    bytes32 public constant MINTER_ROLE =
        keccak256("MINTER_ROLE");

    bytes32 public constant PAUSER_ROLE =
        keccak256("PAUSER_ROLE");

    // =========================
    // SUPPLY MANAGEMENT
    // =========================

    uint256 public constant MAX_SUPPLY =
        1_000_000_000 * 10 ** 6;

    // =========================
    // CUSTOM ERRORS
    // =========================

    error MaxSupplyExceeded(
        uint256 requested,
        uint256 available
    );

    // =========================
    // CONSTRUCTOR
    // =========================

    constructor(address admin)
        ERC20("Pakistani Rupee Token", "PKRT")
    {
        require(admin != address(0), "Invalid admin");

        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, admin);
        _grantRole(PAUSER_ROLE, admin);
    }

    // =========================
    // DECIMALS
    // =========================

    function decimals() public pure override returns (uint8) {
        return 6;
    }

    // =========================
    // MINT
    // =========================

    function mint(address to, uint256 amount)
        external
        onlyRole(MINTER_ROLE)
    {
        uint256 currentSupply = totalSupply();

        uint256 availableSupply =
            MAX_SUPPLY - currentSupply;

        if (amount > availableSupply) {
            revert MaxSupplyExceeded(
                amount,
                availableSupply
            );
        }

        _mint(to, amount);
    }

    // =========================
    // PAUSE
    // =========================

    function pause()
        external
        onlyRole(PAUSER_ROLE)
    {
        _pause();
    }

    function unpause()
        external
        onlyRole(PAUSER_ROLE)
    {
        _unpause();
    }

    // =========================
    // INTERNAL UPDATE
    // =========================

    function _update(
        address from,
        address to,
        uint256 value
    )
        internal
        override(ERC20, ERC20Pausable)
    {
        super._update(from, to, value);
    }
}
