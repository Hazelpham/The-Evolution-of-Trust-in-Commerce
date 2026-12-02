// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title DeliveryEscrow — Automated Shipping-Fee Refund Escrow for E-Commerce
/// @notice Implements the Phase 1 Olist finding: orders delivered >= 4 days late
///         automatically refund 100% of the shipping fee (freight) to the buyer.
/// @dev Compile with EVM version "paris" when deploying to Ganache GUI (no PUSH0 support).
contract DeliveryEscrow {
    // Verified Phase 1 trust breaking point (M1 & M2)
    uint16 public constant DELAY_THRESHOLD_DAYS = 4;

    // Authorized logistics/carrier oracle that reports final delivery delay
    address public immutable oracle;

    // 2-slot storage-packed Order struct (saves ~20,000 SSTORE gas per order vs. 3 slots)
    struct Order {
        address buyer;        // 20 bytes \
        uint80 amount;        // 10 bytes  |-> Slot 1 (32 / 32 bytes; max ~1.2M ETH)
        bool settled;         //  1 byte   |
        bool freightRefunded; //  1 byte  /
        address seller;       // 20 bytes \-> Slot 2 (30 / 32 bytes)
        uint80 freightAmount; // 10 bytes /
    }

    mapping(bytes32 => Order) public orders;

    event OrderCreated(
        bytes32 indexed orderId,
        address indexed buyer,
        address indexed seller,
        uint80 amount,
        uint80 freightAmount
    );

    event OrderSettled(
        bytes32 indexed orderId,
        uint16 delayDays,
        uint80 buyerRefund,
        uint80 sellerPayout,
        bool freightRefunded
    );

    error Unauthorized();
    error OrderAlreadyExists();
    error OrderNotFound();
    error OrderAlreadySettled();
    error InvalidAmount();
    error InvalidSeller();
    error ArrayLengthMismatch();
    error TransferFailed();

    modifier onlyOracle() {
        if (msg.sender != oracle) revert Unauthorized();
        _;
    }

    constructor() {
        oracle = msg.sender;
    }

    /// @notice Helper to hash a raw Olist order_id string into bytes32 (handy in Remix)
    function hashOrderId(string calldata rawOrderId) external pure returns (bytes32) {
        return keccak256(abi.encodePacked(rawOrderId));
    }

    /// @notice Buyer deposits full order payment (items + shipping fee) into escrow
    function createOrder(
        bytes32 orderId,
        address seller,
        uint80 freightAmount
    ) external payable {
        if (msg.value == 0 || msg.value > type(uint80).max || freightAmount > msg.value) {
            revert InvalidAmount();
        }
        if (seller == address(0) || seller == msg.sender) {
            revert InvalidSeller();
        }
        if (orders[orderId].buyer != address(0)) {
            revert OrderAlreadyExists();
        }

        orders[orderId] = Order({
            buyer: msg.sender,
            amount: uint80(msg.value),
            settled: false,
            freightRefunded: false,
            seller: seller,
            freightAmount: freightAmount
        });

        emit OrderCreated(orderId, msg.sender, seller, uint80(msg.value), freightAmount);
    }

    /// @notice Settle a single order once final delivery delay is reported by the oracle
    function settleOrder(bytes32 orderId, uint16 delayDays) external onlyOracle {
        _settle(orderId, delayDays);
    }

    /// @notice Batch-settle multiple orders in one transaction to amortize base 21,000 gas
    function settleBatch(
        bytes32[] calldata orderIds,
        uint16[] calldata delayDaysList
    ) external onlyOracle {
        uint256 len = orderIds.length;
        if (len == 0 || len != delayDaysList.length) revert ArrayLengthMismatch();

        for (uint256 i = 0; i < len; ) {
            _settle(orderIds[i], delayDaysList[i]);
            unchecked {
                ++i;
            }
        }
    }

    /// @dev Checks-Effects-Interactions (CEI) settlement prevents reentrancy & double-refunds
    function _settle(bytes32 orderId, uint16 delayDays) internal {
        Order storage o = orders[orderId];
        if (o.buyer == address(0)) revert OrderNotFound();
        if (o.settled) revert OrderAlreadySettled();

        // Effects first (before external transfers)
        bool triggerRefund = delayDays >= DELAY_THRESHOLD_DAYS;
        uint80 buyerRefund = triggerRefund ? o.freightAmount : 0;
        uint80 sellerPayout = o.amount - buyerRefund;

        o.settled = true;
        o.freightRefunded = triggerRefund && buyerRefund > 0;

        emit OrderSettled(orderId, delayDays, buyerRefund, sellerPayout, o.freightRefunded);

        // Interactions
        if (buyerRefund > 0) {
            (bool okBuyer, ) = o.buyer.call{value: buyerRefund}("");
            if (!okBuyer) revert TransferFailed();
        }
        if (sellerPayout > 0) {
            (bool okSeller, ) = o.seller.call{value: sellerPayout}("");
            if (!okSeller) revert TransferFailed();
        }
    }
}
