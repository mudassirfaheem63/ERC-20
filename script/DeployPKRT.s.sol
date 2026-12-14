// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PKRT} from "../src/PKRT.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata) external view returns (address);
}

contract DeployPKRT {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    function run() public returns (address) {
        address deployer = vm.envAddress("DEPLOYER_ADDRESS");
        vm.startBroadcast();
        PKRT token = new PKRT(deployer);
        // 1000 PKRT mint (6 decimals).
        token.mint(deployer, 1000 * 10 ** 6);
        vm.stopBroadcast();
        return address(token);
    }
}
