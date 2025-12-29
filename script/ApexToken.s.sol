// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Vm.sol";
import {Script, console } from "forge-std/Script.sol";
import "@openzeppelin/contracts/proxy/transparent/ProxyAdmin.sol";
import "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";

import "../src/ApexToken.sol";
import "../test/EmptyContract.sol";


contract ApexTokenScript is Script {
    EmptyContract public emptyContract;
    ApexToken public theApexToken;
    ApexToken public theApexTokenImplementation;
    ProxyAdmin public theApexTokenProxyAdmin;

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployerAddress = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        emptyContract = new EmptyContract();

        TransparentUpgradeableProxy proxyApexToken = new TransparentUpgradeableProxy(address(emptyContract), deployerAddress, "");

        theApexToken = ApexToken(payable(address(proxyApexToken)));

        console.log("ApexToken address======", address(theApexToken));

        theApexTokenImplementation = new ApexToken();
        theApexTokenProxyAdmin = ProxyAdmin(getProxyAdminAddress(address(proxyApexToken)));

        theApexTokenProxyAdmin.upgradeAndCall(
            ITransparentUpgradeableProxy(address(theApexToken)),
            address(theApexTokenImplementation),
            abi.encodeWithSelector(
                ApexToken.initialize.selector,
                10e40,
                msg.sender
            )
        );
        vm.stopBroadcast();
    }

    function getProxyAdminAddress(address proxy) internal view returns (address) {
        address CHEATCODE_ADDRESS = 0x7109709ECfa91a80626fF3989D68f67F5b1DD12D;
        Vm vm = Vm(CHEATCODE_ADDRESS);

        bytes32 adminSlot = vm.load(proxy, ERC1967Utils.ADMIN_SLOT);
        return address(uint160(uint256(adminSlot)));
    }
}
