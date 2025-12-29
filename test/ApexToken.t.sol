// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import { Test, console } from "forge-std/Test.sol";
import { ApexToken } from "../src/ApexToken.sol";

contract ApexTokenTest is Test {
    ApexToken public theApexToken;

    function setUp() public {
        theApexToken = new ApexToken();
    }

    function test_XXX() public {
        console.log("test function");
    }
}
