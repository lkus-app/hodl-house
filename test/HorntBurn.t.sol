// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {HodlShop} from "../contracts/HodlShop.sol";

interface IERC20 {
    function balanceOf(address) external view returns (uint256);
    function approve(address, uint256) external returns (bool);
    function transfer(address, uint256) external returns (bool);
    function allowance(address, address) external view returns (uint256);
}

/// Real $HORNT on an Elysium mainnet fork: shop purchases burn to 0x…dEaD.
/// Run with: forge test --match-contract HorntBurnForkTest -vv
contract HorntBurnForkTest is Test {
    IERC20 constant HORNT = IERC20(0xF4710510DaD5c712eA824E7B90d7C6aa38E7E221);
    address constant DEAD = 0x000000000000000000000000000000000000dEaD;
    address constant HOLDER = 0x50230Ad6909c66F3d39078714009F222d7dA6394; // EOA holding HORNT

    HodlShop shop;

    function setUp() public {
        vm.createSelectFork("elysium");
        shop = new HodlShop(address(HORNT), DEAD);
        shop.setItem(2, 300e18, true, false);
        shop.setItem(101, 10e18, true, true);
    }

    function test_DirectTransferToDeadWorks() public {
        uint256 d0 = HORNT.balanceOf(DEAD);
        vm.prank(HOLDER);
        assertTrue(HORNT.transfer(DEAD, 1e18));
        assertEq(HORNT.balanceOf(DEAD) - d0, 1e18);
    }

    function test_ShopBuyBurnsHornt() public {
        uint256 h0 = HORNT.balanceOf(HOLDER);
        uint256 d0 = HORNT.balanceOf(DEAD);
        vm.startPrank(HOLDER);
        HORNT.approve(address(shop), 310e18);
        shop.buy(2);
        shop.buy(101);
        vm.stopPrank();
        assertEq(h0 - HORNT.balanceOf(HOLDER), 310e18, "holder paid");
        assertEq(HORNT.balanceOf(DEAD) - d0, 310e18, "burned");
        assertEq(HORNT.balanceOf(address(shop)), 0, "shop holds nothing");
        assertEq(HORNT.allowance(HOLDER, address(shop)), 0, "allowance used");
        assertTrue(shop.owns(HOLDER, 2));
    }
}
