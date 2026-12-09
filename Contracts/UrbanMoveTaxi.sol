// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/**
 * @title UrbanMoveTaxi
 * @dev Escrow-based taxi booking and automated fare settlement for UrbanMove Taxi Services.
 */
contract UrbanMoveTaxi {
    enum RideStatus { Requested, Accepted, InProgress, Completed, Cancelled }

    struct Ride {
        uint256 rideId;
        address payable passenger;
        address payable driver;
        string pickupLocation;
        string dropoffLocation;
        uint256 fare;
        RideStatus status;
        uint256 timestamp;
    }

    address public operator;
    uint256 public rideCount;

    mapping(uint256 => Ride) public rides;
    mapping(address => bool) public verifiedDrivers;

    event DriverVerified(address indexed driver);
    event RideRequested(uint256 indexed rideId, address indexed passenger, string pickup, string dropoff, uint256 fare);
    event RideAccepted(uint256 indexed rideId, address indexed driver);
    event RideStarted(uint256 indexed rideId, address indexed driver);
    event RideCompleted(uint256 indexed rideId, address indexed passenger, address indexed driver, uint256 fare);
    event RideCancelled(uint256 indexed rideId, address indexed cancelledBy, uint256 refundedAmount);

    modifier onlyOperator() {
        require(msg.sender == operator, "Only UrbanMove operator can perform this action");
        _;
    }

    constructor() {
        operator = msg.sender;
    }

    // 1. Register SPSV-verified taxi driver
    function registerDriver(address _driver) external onlyOperator {
        require(_driver != address(0), "Invalid driver address");
        verifiedDrivers[_driver] = true;
        emit DriverVerified(_driver);
    }

    // 2. Passenger requests a ride and locks fare in escrow
    function requestRide(string memory _pickup, string memory _dropoff) external payable {
        require(msg.value > 0, "Fare must be greater than zero");
        require(bytes(_pickup).length > 0 && bytes(_dropoff).length > 0, "Locations cannot be empty");

        rideCount++;
        rides[rideCount] = Ride({
            rideId: rideCount,
            passenger: payable(msg.sender),
            driver: payable(address(0)),
            pickupLocation: _pickup,
            dropoffLocation: _dropoff,
            fare: msg.value,
            status: RideStatus.Requested,
            timestamp: block.timestamp
        });

        emit RideRequested(rideCount, msg.sender, _pickup, _dropoff, msg.value);
    }

    // 3. Verified driver accepts the ride
    function acceptRide(uint256 _rideId) external {
        Ride storage ride = rides[_rideId];
        require(ride.rideId != 0, "Ride does not exist");
        require(verifiedDrivers[msg.sender], "Driver is not verified");
        require(ride.status == RideStatus.Requested, "Ride is not available");
        require(msg.sender != ride.passenger, "Passenger cannot accept own ride");

        ride.driver = payable(msg.sender);
        ride.status = RideStatus.Accepted;

        emit RideAccepted(_rideId, msg.sender);
    }

    // 4. Driver confirms passenger pickup
    function startRide(uint256 _rideId) external {
        Ride storage ride = rides[_rideId];
        require(msg.sender == ride.driver, "Only assigned driver can start the ride");
        require(ride.status == RideStatus.Accepted, "Ride must be accepted first");

        ride.status = RideStatus.InProgress;
        emit RideStarted(_rideId, msg.sender);
    }

    // 5. Passenger confirms arrival -> releases escrowed fare to driver
    function completeRide(uint256 _rideId) external {
        Ride storage ride = rides[_rideId];
        require(msg.sender == ride.passenger, "Only passenger can confirm arrival");
        require(ride.status == RideStatus.InProgress, "Ride is not in progress");

        ride.status = RideStatus.Completed;
        uint256 payment = ride.fare;

        (bool success, ) = ride.driver.call{value: payment}("");
        require(success, "Fare transfer to driver failed");

        emit RideCompleted(_rideId, ride.passenger, ride.driver, payment);
    }

    // 6. Cancel ride before journey starts and refund passenger
    function cancelRide(uint256 _rideId) external {
        Ride storage ride = rides[_rideId];
        require(ride.rideId != 0, "Ride does not exist");
        require(msg.sender == ride.passenger || msg.sender == ride.driver, "Unauthorized caller");
        require(
            ride.status == RideStatus.Requested || ride.status == RideStatus.Accepted,
            "Cannot cancel a ride already in progress or completed"
        );

        ride.status = RideStatus.Cancelled;
        uint256 refund = ride.fare;

        (bool success, ) = ride.passenger.call{value: refund}("");
        require(success, "Refund transfer failed");

        emit RideCancelled(_rideId, msg.sender, refund);
    }
}