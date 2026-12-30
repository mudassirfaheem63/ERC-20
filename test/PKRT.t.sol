// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {PKRT} from "../src/PKRT.sol";

contract PKRTTest is Test {
    PKRT public token;
    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        token = new PKRT(owner);
    }

    function test_NameSymbolDecimalsOwner() public view {
        assertEq(token.name(), "Pakistani Rupee Token");
        assertEq(token.symbol(), "PKRT");
        assertEq(token.decimals(), 18);
        assertEq(token.owner(), owner);
        assertEq(token.totalSupply(), 0);
    }

    function test_OwnerCanMint() public {
        vm.prank(owner);
        token.mint(alice, 1000 * 10 ** 18);

        assertEq(token.balanceOf(alice), 1000 * 10 ** 18);
        assertEq(token.totalSupply(), 1000 * 10 ** 18);
    }

    function test_NonOwnerCannotMint() public {
        vm.prank(alice);
        vm.expectRevert();
        token.mint(alice, 100 * 10 ** 18);
    }

    function test_Transfer() public {
        vm.prank(owner);
        token.mint(alice, 100 * 10 ** 18);

        vm.prank(alice);
        token.transfer(bob, 40 * 10 ** 18);

        assertEq(token.balanceOf(alice), 60 * 10 ** 18);
        assertEq(token.balanceOf(bob), 40 * 10 ** 18);
    }

    function test_ApproveAndTransferFrom() public {
        vm.prank(owner);
        token.mint(alice, 100 * 10 ** 18);

        vm.prank(alice);
        token.approve(bob, 30 * 10 ** 18);

        vm.prank(bob);
        token.transferFrom(alice, bob, 30 * 10 ** 18);

        assertEq(token.balanceOf(bob), 30 * 10 ** 18);
        assertEq(token.allowance(alice, bob), 0);
    }

    function test_PermitBySignature() public {
        uint256 alicePrivateKey = 0xA11CE;
        address aliceWallet = vm.addr(alicePrivateKey);
        uint256 amount = 25 * 10 ** 18;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"),
                aliceWallet,
                bob,
                amount,
                token.nonces(aliceWallet),
                deadline
            )
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), structHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(alicePrivateKey, digest);

        token.permit(aliceWallet, bob, amount, deadline, v, r, s);

        assertEq(token.allowance(aliceWallet, bob), amount);
    }
}
