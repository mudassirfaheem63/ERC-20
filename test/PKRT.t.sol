
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {PKRT} from "../src/PKRT.sol";

contract PKRTSupplyTest is Test {

    PKRT public pkrt;

    address public admin;
    address public alice;

    function setUp() public {
        admin = makeAddr("admin");
        alice = makeAddr("alice");

        pkrt = new PKRT(admin);
    }

    // =========================
    // TEST 1: MAX SUPPLY
    // =========================

    function testMaxSupplyValue() public {
        assertEq(
            pkrt.MAX_SUPPLY(),
            1_000_000_000 * 10 ** 6
        );
    }

    // =========================
    // TEST 2: MINT WITHIN LIMIT
    // =========================

    function testMintWithinLimit() public {

        uint256 amount = 500_000_000 * 10 ** 6;

        vm.prank(admin);
        pkrt.mint(alice, amount);

        assertEq(pkrt.totalSupply(), amount);
        assertEq(pkrt.balanceOf(alice), amount);
    }

    // =========================
    // TEST 3: MINT EXACT MAX SUPPLY
    // =========================

    function testMintExactMaxSupply() public {

        uint256 maxSupply = pkrt.MAX_SUPPLY();

        vm.prank(admin);
        pkrt.mint(alice, maxSupply);

        assertEq(pkrt.totalSupply(), maxSupply);
    }

    // =========================
    // TEST 4: EXCEED MAX SUPPLY
    // =========================

    function testCannotExceedMaxSupply() public {

        uint256 maxSupply = pkrt.MAX_SUPPLY();

        vm.prank(admin);
        pkrt.mint(alice, maxSupply);

        vm.expectRevert(
            abi.encodeWithSelector(
                PKRT.MaxSupplyExceeded.selector,
                1,
                0
            )
        );

        vm.prank(admin);
        pkrt.mint(alice, 1);
    }

    // =========================
    // TEST 5: CUMULATIVE MINT LIMIT
    // =========================

    function testCumulativeMintLimit() public {

        uint256 firstMint = 600_000_000 * 10 ** 6;
        uint256 secondMint = 400_000_000 * 10 ** 6;

        vm.startPrank(admin);

        pkrt.mint(alice, firstMint);
        pkrt.mint(alice, secondMint);

        vm.stopPrank();

        assertEq(
            pkrt.totalSupply(),
            pkrt.MAX_SUPPLY()
        );
    }

    // =========================
    // TEST 6: PARTIAL EXCESS MINT
    // =========================

    function testCannotPartiallyExceedMaxSupply() public {

        uint256 maxSupply = pkrt.MAX_SUPPLY();

        vm.prank(admin);
        pkrt.mint(alice, maxSupply - 100);

        vm.expectRevert(
            abi.encodeWithSelector(
                PKRT.MaxSupplyExceeded.selector,
                101,
                100
            )
        );

        vm.prank(admin);
        pkrt.mint(alice, 101);
    }

    // =========================
    // TEST 7: BURN CREATES SUPPLY CAPACITY
    // =========================

    function testBurnCreatesSupplyCapacity() public {

        uint256 maxSupply = pkrt.MAX_SUPPLY();

        vm.prank(admin);
        pkrt.mint(alice, maxSupply);

        vm.prank(alice);
        pkrt.burn(100 * 10 ** 6);

        assertEq(
            pkrt.totalSupply(),
            maxSupply - 100 * 10 ** 6
        );

        vm.prank(admin);
        pkrt.mint(alice, 100 * 10 ** 6);

        assertEq(
            pkrt.totalSupply(),
            maxSupply
        );
    }

    // =========================
    // TEST 8: UNAUTHORIZED MINT
    // =========================

    function testUnauthorizedMintStillReverts() public {

        vm.expectRevert();

        vm.prank(alice);
        pkrt.mint(alice, 100 * 10 ** 6);
    }
}
