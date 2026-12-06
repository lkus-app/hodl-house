// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {HodlShop} from "../contracts/HodlShop.sol";

/// Standard ERC-20 that returns bool.
contract MockToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external virtual returns (bool) {
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

/// USDT-style token: transferFrom returns nothing.
contract NoReturnToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external {
        allowance[msg.sender][spender] = amount;
    }

    function transferFrom(address from, address to, uint256 amount) external {
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
    }
}

/// Token that returns false instead of reverting.
contract FalseToken {
    function transferFrom(address, address, uint256) external pure returns (bool) {
        return false;
    }
}

/// Token that tries to re-enter `buy` during transferFrom.
contract ReentrantToken is MockToken {
    HodlShop public shop;
    uint256 public itemId;

    function arm(HodlShop shop_, uint256 itemId_) external {
        shop = shop_;
        itemId = itemId_;
    }

    function transferFrom(address from, address to, uint256 amount) external override returns (bool) {
        if (address(shop) != address(0)) {
            HodlShop s = shop;
            shop = HodlShop(address(0));
            s.buy(itemId); // msg.sender is this token: has no allowance, must not grant anything for free
        }
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

contract HodlShopTest is Test {
    event Purchased(address indexed buyer, uint256 indexed itemId, uint256 price);

    MockToken token;
    HodlShop shop;
    address pool = makeAddr("pool");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public virtual {
        token = new MockToken();
        shop = new HodlShop(address(token), pool);
        _listAll(shop);
        token.mint(alice, 10_000e18);
        vm.prank(alice);
        token.approve(address(shop), type(uint256).max);
    }

    /// Same ids, prices and flags as the README `setItems` call.
    function _listAll(HodlShop s) internal {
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
        s.setItems(ids, prices, cons);
    }

    // ---- constructor ----

    function test_ConstructorSetsState() public view {
        assertEq(shop.owner(), address(this));
        assertEq(shop.pool(), pool);
        assertEq(shop.token(), address(token));
    }

    function test_ConstructorRejectsZero() public {
        vm.expectRevert(HodlShop.ZeroAddress.selector);
        new HodlShop(address(0), pool);
        vm.expectRevert(HodlShop.ZeroAddress.selector);
        new HodlShop(address(token), address(0));
    }

    function test_ConstructorRejectsTokenWithoutCode() public {
        vm.expectRevert(HodlShop.NotAContract.selector);
        new HodlShop(makeAddr("eoa"), pool);
    }

    // ---- buy ----

    function test_BuyExclusivePaysPoolAndRecordsOwnership() public {
        vm.expectEmit(true, true, false, true, address(shop));
        emit Purchased(alice, 1, 500e18);
        vm.prank(alice);
        shop.buy(1);

        assertEq(token.balanceOf(pool), 500e18);
        assertEq(token.balanceOf(alice), 9_500e18);
        assertEq(token.balanceOf(address(shop)), 0);
        assertTrue(shop.owns(alice, 1));
        uint256[] memory owned = shop.ownedItems(alice);
        assertEq(owned.length, 1);
        assertEq(owned[0], 1);
    }

    function test_BuyExclusiveTwiceReverts() public {
        vm.startPrank(alice);
        shop.buy(2);
        vm.expectRevert(HodlShop.AlreadyOwned.selector);
        shop.buy(2);
        vm.stopPrank();
    }

    function test_ConsumableRepeatableAndNotRecorded() public {
        vm.startPrank(alice);
        shop.buy(101);
        shop.buy(101);
        shop.buy(103);
        vm.stopPrank();
        assertEq(token.balanceOf(pool), 120e18);
        assertFalse(shop.owns(alice, 101));
        assertEq(shop.ownedItems(alice).length, 0);
    }

    function test_BuyAllExclusivesRestoreList() public {
        vm.startPrank(alice);
        for (uint256 i = 1; i <= 11; i++) shop.buy(i);
        vm.stopPrank();
        uint256[] memory owned = shop.ownedItems(alice);
        assertEq(owned.length, 11);
        for (uint256 i = 0; i < 11; i++) assertEq(owned[i], i + 1);
        assertEq(token.balanceOf(pool), 3_950e18);
        assertEq(shop.ownedItems(bob).length, 0);
    }

    function test_BuyUnlistedReverts() public {
        vm.prank(alice);
        vm.expectRevert(HodlShop.NotForSale.selector);
        shop.buy(42);
    }

    function test_BuyDeactivatedReverts() public {
        shop.setItem(5, 200e18, false, false);
        vm.prank(alice);
        vm.expectRevert(HodlShop.NotForSale.selector);
        shop.buy(5);
    }

    function test_BuyWithoutApprovalRevertsAndRecordsNothing() public {
        token.mint(bob, 1_000e18);
        vm.prank(bob);
        vm.expectRevert(); // allowance underflow in the token
        shop.buy(1);
        assertFalse(shop.owns(bob, 1));
        assertEq(shop.ownedItems(bob).length, 0);
    }

    function test_BuyWithoutBalanceReverts() public {
        vm.startPrank(bob);
        token.approve(address(shop), type(uint256).max);
        vm.expectRevert();
        shop.buy(8);
        vm.stopPrank();
        assertFalse(shop.owns(bob, 8));
    }

    function test_PriceChangeAppliesToNextBuy() public {
        shop.setItem(11, 1e18, true, false);
        vm.prank(alice);
        shop.buy(11);
        assertEq(token.balanceOf(pool), 1e18);
    }

    function test_SetPoolRedirectsPayments() public {
        address pool2 = makeAddr("pool2");
        shop.setPool(pool2);
        vm.prank(alice);
        shop.buy(9);
        assertEq(token.balanceOf(pool2), 150e18);
        assertEq(token.balanceOf(pool), 0);
    }

    // ---- token quirks ----

    function test_NoReturnTokenWorks() public {
        NoReturnToken t = new NoReturnToken();
        HodlShop s = new HodlShop(address(t), pool);
        s.setItem(1, 5e18, true, false);
        t.mint(alice, 5e18);
        vm.startPrank(alice);
        t.approve(address(s), 5e18);
        s.buy(1);
        vm.stopPrank();
        assertEq(t.balanceOf(pool), 5e18);
        assertTrue(s.owns(alice, 1));
    }

    function test_FalseReturningTokenReverts() public {
        FalseToken t = new FalseToken();
        HodlShop s = new HodlShop(address(t), pool);
        s.setItem(1, 5e18, true, false);
        vm.prank(alice);
        vm.expectRevert(HodlShop.TransferFailed.selector);
        s.buy(1);
        assertFalse(s.owns(alice, 1));
    }

    function test_ReentrancyGivesNothingFree() public {
        ReentrantToken t = new ReentrantToken();
        HodlShop s = new HodlShop(address(t), pool);
        s.setItem(1, 5e18, true, false);
        s.setItem(2, 5e18, true, false);
        t.mint(alice, 5e18);
        vm.prank(alice);
        t.approve(address(s), 5e18);
        t.arm(s, 2);
        vm.prank(alice);
        vm.expectRevert(); // nested buy from the token has no allowance
        s.buy(1);
        assertFalse(s.owns(alice, 1));
        assertFalse(s.owns(address(t), 2));
    }

    // ---- admin ----

    function test_OnlyOwnerAdmin() public {
        uint256[] memory a = new uint256[](0);
        uint128[] memory b = new uint128[](0);
        bool[] memory c = new bool[](0);
        vm.startPrank(alice);
        vm.expectRevert(HodlShop.NotOwner.selector);
        shop.setItem(1, 1, true, false);
        vm.expectRevert(HodlShop.NotOwner.selector);
        shop.setItems(a, b, c);
        vm.expectRevert(HodlShop.NotOwner.selector);
        shop.setPool(alice);
        vm.expectRevert(HodlShop.NotOwner.selector);
        shop.transferOwnership(alice);
        vm.stopPrank();
    }

    function test_SetItemsLengthMismatch() public {
        uint256[] memory ids = new uint256[](2);
        uint128[] memory prices = new uint128[](1);
        bool[] memory cons = new bool[](2);
        vm.expectRevert(bytes("length mismatch"));
        shop.setItems(ids, prices, cons);
    }

    function test_SetPoolZeroReverts() public {
        vm.expectRevert(HodlShop.ZeroAddress.selector);
        shop.setPool(address(0));
    }

    function test_TransferOwnership() public {
        shop.transferOwnership(bob);
        assertEq(shop.owner(), bob);
        vm.expectRevert(HodlShop.NotOwner.selector);
        shop.setPool(bob);
        vm.prank(bob);
        shop.setPool(bob);
        assertEq(shop.pool(), bob);
        vm.prank(bob);
        vm.expectRevert(HodlShop.ZeroAddress.selector);
        shop.transferOwnership(address(0));
    }

    function test_ItemsGetterMatchesGameDecoding() public view {
        (uint128 price, bool active, bool consumable) = shop.items(102);
        assertEq(price, 50e18);
        assertTrue(active);
        assertTrue(consumable);
    }

    // ---- fuzz ----

    function testFuzz_BuyChargesExactPrice(uint128 price, uint256 itemId) public {
        price = uint128(bound(price, 0, 10_000e18));
        shop.setItem(itemId, price, true, false);
        uint256 before = token.balanceOf(pool);
        vm.prank(alice);
        shop.buy(itemId);
        assertEq(token.balanceOf(pool) - before, price);
        assertTrue(shop.owns(alice, itemId));
    }
}

/// Same suite, run against a fork of Elysium testnet (chain 99801).
/// Run with: forge test --match-contract HodlShopElysiumForkTest
contract HodlShopElysiumForkTest is HodlShopTest {
    function setUp() public override {
        vm.createSelectFork("elysium_testnet");
        assertEq(block.chainid, 99801);
        super.setUp();
    }
}

/// Same suite, run against a fork of Elysium mainnet (chain 99901).
/// Run with: forge test --match-contract HodlShopElysiumMainnetForkTest
contract HodlShopElysiumMainnetForkTest is HodlShopTest {
    function setUp() public override {
        vm.createSelectFork("elysium");
        assertEq(block.chainid, 99901);
        super.setUp();
    }
}
