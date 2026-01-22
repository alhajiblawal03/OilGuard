OilGuard  Supply Chain Verification for Oil Products

 Overview
OilGuard is a Claritybased smart contract designed to provide transparent, immutable supply chain verification for oil products from wellhead to consumer. Built on the Stacks blockchain, it enables all supply chain participants to track, verify, and authenticate oil shipments in realtime.

 Features
 MultiParticipant Support: Manages five participant types: wellheads, transporters, refineries, distributors, and consumers
 Shipment Tracking: Create and monitor shipments through five lifecycle stages (initiated, intransit, received, processed, delivered)
 Audit Trail: Complete historical record of all shipment updates with timestamps and location data
 Authenticity Verification: Contract owner can verify shipment authenticity to ensure product integrity
 Access Control: Rolebased permissions ensure only authorized participants can update shipment information
 Immutable Records: All transactions recorded on the Stacks blockchain for permanent verification

 Contract Architecture

 Constants
 Participant Types: WELLHEAD (0), TRANSPORTER (1), REFINERY (2), DISTRIBUTOR (3), CONSUMER (4)
 Shipment Status: STATUSINITIATED (0), STATUSINTRANSIT (1), STATUSRECEIVED (2), STATUSPROCESSED (3), STATUSDELIVERED (4)

 Data Maps
 participants: Stores participant details including name, type, registration block, and verification status
 shipments: Maintains active shipment information including product name, quantity, status, and verification state
 shipmenthistory: Creates an immutable audit trail of all shipment status updates

 Public Functions
 registerparticipant: New supply chain participants register with their name and role type
 verifyparticipant: Contract owner authorizes participants for participation (requires owner verification)
 createshipment: Initiate a new shipment with product details, destination, and quantity
 updateshipmentstatus: Participants update shipment status and location information during transit
 verifyshipment: Contract owner authenticates shipment legitimacy on the blockchain

 ReadOnly Functions
 getparticipant: Retrieve participant details by address
 getshipment: Query current shipment information by ID
 getshipmenthistory: Access historical audit trail entries for specific shipments

 Usage

 1. Register as a Participant
clarity
(contractcall? .oilguard registerparticipant "Gulf Oil Wellhead" 0)


 2. Verify Participants (Owner Only)

plaintext
(contractcall? .oilguard verifyparticipant 'ST1234...)


 3. Create a Shipment

plaintext
(contractcall? .oilguard createshipment "Crude Oil Grade A" 'ST5678... 1000)


 4. Update Shipment Status

plaintext
(contractcall? .oilguard updateshipmentstatus 0 1 "Port of Houston")


 5. Verify Shipment Authenticity

plaintext
(contractcall? .oilguard verifyshipment 0)


 Error Codes

 401 (Unauthorized): Caller lacks required permissions for the operation
 402 (Invalid Participant): Participant address not registered or invalid
 403 (Shipment Not Found): Referenced shipment does not exist in contract
 404 (Invalid Status): Provided status value is outside valid range
 405 (Already Exists): Participant address already registered in system


 Security Considerations

 Only the contract owner can verify participants and shipments
 Participants must be registered before they can manage shipments
 All status updates include handler identification and timestamp for accountability
 Historical records cannot be modified, ensuring immutable audit trails
 Access control prevents unauthorized status manipulations


 Testing

Run Clarinet checks to validate contract syntax:

shellscript
clarinet check

📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

🙋‍♂️ Support
Documentation

Stacks Documentation
Clarity Language Reference
