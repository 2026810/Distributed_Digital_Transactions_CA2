import json
import os
from web3 import Web3

# Connect to local Ganache blockchain
GANACHE_URL = "http://127.0.0.1:7545"
web3 = Web3(Web3.HTTPProvider(GANACHE_URL))

if not web3.is_connected():
    raise ConnectionError("Failed to connect to Ganache on port 7545. Ensure Ganache is running.")

print(f"Connected to Ganache | Latest Block: {web3.eth.block_number}")

# Load contract ABI from the same Scripts directory
abi_path = os.path.join(os.path.dirname(__file__), "abi.json")
with open(abi_path, "r") as f:
    contract_abi = json.load(f)

CONTRACT_ADDRESS = Web3.to_checksum_address("0x491C220D398a84604517848280CAFF9632C58920")
contract = web3.eth.contract(address=CONTRACT_ADDRESS, abi=contract_abi)

# Query on-chain state
operator = contract.functions.operator().call()
total_rides = contract.functions.rideCount().call()

print(f"UrbanMove Operator Address : {operator}")
print(f"Total Rides Recorded       : {total_rides}")

status_labels = ["Requested", "Accepted", "InProgress", "Completed", "Cancelled"]

for ride_id in range(1, total_rides + 1):
    ride = contract.functions.rides(ride_id).call()
    fare_eth = web3.from_wei(ride[5], "ether")
    status_text = status_labels[ride[6]]
    print(f"\n--- Ride #{ride[0]} ---")
    print(f"Passenger : {ride[1]}")
    print(f"Driver    : {ride[2]}")
    print(f"Route     : {ride[3]} -> {ride[4]}")
    print(f"Fare      : {fare_eth} ETH")
    print(f"Status    : {status_text}")