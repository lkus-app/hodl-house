// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {HodlShop} from "../contracts/HodlShop.sol";
import {TestHodl} from "../test/mocks/TestHodl.sol";

/// End-to-end smoke test on a live chain with a worthless test token.
/// Deploys TestHodl + HodlShop, lists the items, then runs the same calls the game makes:
/// approve + buy (exclusive), buy (consumable, twice), direct transfer to the pool.
///
/// Elysium mainnet:
///   forge script script/SmokeTest.s.sol --rpc-url elysium --broadcast --private-key $DEPLOYER_KEY
/// Dry run (no broadcast, simulates against live state):
///   forge script script/SmokeTest.s.sol --rpc-url elysium --sender <address>
contract SmokeTest is Script {
    function run() external {
        // Test pool: a fixed address nobody controls, so token movement is easy to see.
        address pool = address(uint160(uint256(keccak256("hodl-house-test-pool"))));

        vm.startBroadcast();
        address me = msg.sender;

        TestHodl token = new TestHodl();
        HodlShop shop = new HodlShop(address(token), pool);

        uint256[] memory ids = new uint256[](14);
        uint128[] memory prices = new uint128[](14);
        bool[] memory cons = new bool[](14);
        uint128[14] memory p = [
            uint128(500e18), 300e18, 400e18, 250e18, 200e18, 600e18, 350e18,
            800e18, 150e18, 300e18, 100e18, 10e18, 50e18, 100e18
        ];
        for (uint256 i = 0; i < 14; i++) {
            ids[i] = i < 11 ? i + 1 : 101 + (i - 11);
            prices[i] = p[i];
            cons[i] = i >= 11;
        }
        shop.setItems(ids, prices, cons);

        token.mint(me, 2_000e18);
        token.approve(address(shop), 520e18); // exact amount, like the game's approve step
        shop.buy(1);   // Founder Pass, 500
        shop.buy(101); // 100 gems, 10
        shop.buy(101); // again: consumables can repeat
        token.transfer(pool, 300e18); // direct-transfer mode: Diamond Glass facade price
        vm.stopBroadcast();

        uint256[] memory owned = shop.ownedItems(me);
        require(owned.length == 1 && owned[0] == 1, "ownedItems wrong");
        require(shop.owns(me, 1), "owns wrong");
        require(token.balanceOf(pool) == 820e18, "pool balance wrong");
        require(token.balanceOf(me) == 1_180e18, "buyer balance wrong");
        require(token.balanceOf(address(shop)) == 0, "shop holds tokens");
        require(token.allowance(me, address(shop)) == 0, "allowance left");

        console.log("token", address(token));
        console.log("shop ", address(shop));
        console.log("pool ", pool);
        console.log("SMOKE TEST PASSED");
    }
}
