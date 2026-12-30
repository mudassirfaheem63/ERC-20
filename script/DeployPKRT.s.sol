// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {PKRT} from "../src/PKRT.sol";

contract DeployPKRT is Script {
    function run() external returns (address token) {
        uint256 deployerPrivateKey = uint256(vm.envBytes32("PRIVATE_KEY"));
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        PKRT pkrt = new PKRT(deployer);
        pkrt.mint(deployer, 1000 * 10 ** 18);

        vm.stopBroadcast();

        token = address(pkrt);
        console2.log("TOKEN_ADDRESS=%s", token);
        console2.log("OWNER=%s", deployer);
    }
}
