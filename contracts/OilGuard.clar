;; OilGuard - Supply Chain Verification for Oil Products
;; This contract tracks oil products from wellhead to consumer

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u401))
(define-constant err-invalid-participant (err u402))
(define-constant err-shipment-not-found (err u403))
(define-constant err-invalid-status (err u404))
(define-constant err-already-exists (err u405))

;; Participant Types
(define-constant WELLHEAD u0)
(define-constant TRANSPORTER u1)
(define-constant REFINERY u2)
(define-constant DISTRIBUTOR u3)
(define-constant CONSUMER u4)

;; Shipment Status
(define-constant STATUS-INITIATED u0)
(define-constant STATUS-IN-TRANSIT u1)
(define-constant STATUS-RECEIVED u2)
(define-constant STATUS-PROCESSED u3)
(define-constant STATUS-DELIVERED u4)

;; Data Maps
(define-map participants
  { address: principal }
  {
    name: (string-ascii 128),
    participant-type: uint,
    registration-block: uint,
    verified: bool
  }
)

(define-map shipments
  { shipment-id: uint }
  {
    product-name: (string-ascii 128),
    origin: principal,
    destination: principal,
    quantity: uint,
    status: uint,
    created-block: uint,
    last-updated: uint,
    verified: bool,
    update-counter: uint
  }
)

(define-map shipment-history
  { shipment-id: uint, update-index: uint }
  {
    status: uint,
    handler: principal,
    timestamp: uint,
    location: (string-ascii 128)
  }
)

(define-data-var shipment-counter uint u0)

;; Register a new participant in the supply chain
(define-public (register-participant (name (string-ascii 128)) (participant-type uint))
  (begin
    (asserts! (> (len name) u0) err-invalid-participant)
    (asserts! (< participant-type u5) err-invalid-participant)
    (asserts! (is-none (map-get? participants { address: tx-sender })) err-already-exists)
    (map-set participants
      { address: tx-sender }
      {
        name: name,
        participant-type: participant-type,
        registration-block: block-height,
        verified: false
      }
    )
    (ok true)
  )
)

;; Verify a participant (only contract owner)
(define-public (verify-participant (address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (not (is-eq address tx-sender)) err-invalid-participant)
    (match (map-get? participants { address: address })
      participant
        (begin
          (map-set participants
            { address: address }
            (merge participant { verified: true })
          )
          (ok true)
        )
      err-invalid-participant
    )
  )
)

;; Initiate a shipment
(define-public (create-shipment (product-name (string-ascii 128)) (destination principal) (quantity uint))
  (begin
    (asserts! (> (len product-name) u0) err-invalid-participant)
    (asserts! (not (is-eq destination tx-sender)) err-invalid-participant)
    (asserts! (> quantity u0) err-invalid-participant)
    (let
      (
        (shipment-id (var-get shipment-counter))
      )
      (asserts! (is-some (map-get? participants { address: tx-sender })) err-invalid-participant)
    (map-set shipments
      { shipment-id: shipment-id }
      {
        product-name: product-name,
        origin: tx-sender,
        destination: destination,
        quantity: quantity,
        status: STATUS-INITIATED,
        created-block: block-height,
        last-updated: block-height,
        verified: false,
        update-counter: u0
      }
    )
    (map-set shipment-history
      { shipment-id: shipment-id, update-index: u0 }
      {
        status: STATUS-INITIATED,
        handler: tx-sender,
        timestamp: block-height,
        location: ""
      }
    )
      (var-set shipment-counter (+ shipment-id u1))
      (ok shipment-id)
    )
  )
)

;; Update shipment status
(define-public (update-shipment-status (shipment-id uint) (new-status uint) (location (string-ascii 128)))
  (begin
    (asserts! (> (len location) u0) err-invalid-participant)
    (match (map-get? shipments { shipment-id: shipment-id })
      shipment
        (begin
          (asserts! (< new-status u5) err-invalid-status)
          (asserts! (is-some (map-get? participants { address: tx-sender })) err-invalid-participant)
        (let
          (
            (next-index (+ (get update-counter shipment) u1))
          )
          (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment
              {
                status: new-status,
                last-updated: block-height,
                update-counter: next-index
              }
            )
          )
          (map-set shipment-history
            { shipment-id: shipment-id, update-index: next-index }
            {
              status: new-status,
              handler: tx-sender,
              timestamp: block-height,
              location: location
            }
          )
          (ok true)
        )
      )
      err-shipment-not-found
    )
  )
)

;; Verify shipment authenticity
(define-public (verify-shipment (shipment-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (match (map-get? shipments { shipment-id: shipment-id })
      shipment
        (begin
          (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment { verified: true })
          )
          (ok true)
        )
      err-shipment-not-found
    )
  )
)

;; Get participant details
(define-read-only (get-participant (address principal))
  (map-get? participants { address: address })
)

;; Get shipment details
(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

;; Get shipment history entry
(define-read-only (get-shipment-history (shipment-id uint) (update-index uint))
  (map-get? shipment-history { shipment-id: shipment-id, update-index: update-index })
)
