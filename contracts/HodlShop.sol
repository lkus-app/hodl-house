// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title HodlShop
/// @notice Sells Hold And Rent House in-game items for an ERC-20 token.
///         Every payment goes straight from the buyer to the pool wallet:
///         this contract never holds tokens.
///         Exclusive (non-consumable) items are recorded on-chain so the game
///         can restore them on any device with `ownedItems`.
/// @dev Not audited. Review and test before mainnet use.
contract HodlShop {
    struct Item {
        uint128 price;      // in token base units (with decimals)
        bool active;
        bool consumable;    // gem packs: can be bought again, not recorded as owned
    }

    address public owner;
    address public pool;
    address public immutable token;

    mapping(uint256 => Item) public items;
    mapping(address => mapping(uint256 => bool)) public owns;
    mapping(address => uint256[]) private _owned;

    event Purchased(address indexed buyer, uint256 indexed itemId, uint256 price);
    event ItemSet(uint256 indexed itemId, uint128 price, bool active, bool consumable);
    event PoolChanged(address indexed pool);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error ZeroAddress();
    error NotAContract();
    error NotForSale();
    error AlreadyOwned();
    error TransferFailed();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor(address token_, address pool_) {
        if (token_ == address(0) || pool_ == address(0)) revert ZeroAddress();
        // A call to an address without code succeeds with empty return data,
        // which would let `buy` pass without moving any tokens.
        if (token_.code.length == 0) revert NotAContract();
        token = token_;
        pool = pool_;
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
        emit PoolChanged(pool_);
    }

    /// @notice Buy one item. Approve this contract for at least the price first.
    function buy(uint256 itemId) external {
        Item memory it = items[itemId];
        if (!it.active) revert NotForSale();
        if (!it.consumable) {
            if (owns[msg.sender][itemId]) revert AlreadyOwned();
            owns[msg.sender][itemId] = true;
            _owned[msg.sender].push(itemId);
        }
        emit Purchased(msg.sender, itemId, it.price);
        _safeTransferFrom(msg.sender, pool, it.price);
    }

    /// @notice Exclusive items a wallet owns, for restoring purchases in the game.
    function ownedItems(address account) external view returns (uint256[] memory) {
        return _owned[account];
    }

    // ---- admin ----

    function setItem(uint256 itemId, uint128 price, bool active, bool consumable) external onlyOwner {
        items[itemId] = Item(price, active, consumable);
        emit ItemSet(itemId, price, active, consumable);
    }

    function setItems(
        uint256[] calldata ids,
        uint128[] calldata prices,
        bool[] calldata consumable
    ) external onlyOwner {
        require(ids.length == prices.length && ids.length == consumable.length, "length mismatch");
        for (uint256 i = 0; i < ids.length; i++) {
            items[ids[i]] = Item(prices[i], true, consumable[i]);
            emit ItemSet(ids[i], prices[i], true, consumable[i]);
        }
    }

    function setPool(address pool_) external onlyOwner {
        if (pool_ == address(0)) revert ZeroAddress();
        pool = pool_;
        emit PoolChanged(pool_);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    // ---- internal ----

    function _safeTransferFrom(address from, address to, uint256 amount) private {
        // transferFrom(address,address,uint256) = 0x23b872dd
        (bool ok, bytes memory data) = token.call(abi.encodeWithSelector(0x23b872dd, from, to, amount));
        if (!ok || (data.length != 0 && !abi.decode(data, (bool)))) revert TransferFailed();
    }
}
