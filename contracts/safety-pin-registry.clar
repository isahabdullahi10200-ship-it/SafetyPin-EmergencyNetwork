;; title: safety-pin-registry
;; version: 1.0.0
;; summary: Track safety pin dispensers with pin inventory, size variety, and dispenser security
;; description: Main registry contract managing dispenser locations, pin inventory, and access control

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INSUFFICIENT_PINS (err u102))
(define-constant ERR_INVALID_SIZE (err u103))
(define-constant ERR_ALREADY_EXISTS (err u104))
(define-constant ERR_UNAUTHORIZED (err u105))

;; Pin sizes
(define-constant SIZE_SMALL u0)
(define-constant SIZE_MEDIUM u1)
(define-constant SIZE_LARGE u2)

;; data vars
(define-data-var next-dispenser-id uint u1)
(define-data-var total-dispensers uint u0)
(define-data-var total-pins-dispensed uint u0)

;; data maps
;; Dispenser registry with location and security info
(define-map dispensers
  { dispenser-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    is-active: bool,
    security-level: uint,
    total-dispensed: uint,
    created-at: uint
  }
)

;; Pin inventory by dispenser and size
(define-map pin-inventory
  { dispenser-id: uint, size: uint }
  { count: uint, last-restocked: uint }
)

;; Usage tracking
(define-map usage-history
  { dispenser-id: uint, block-height: uint }
  { pins-dispensed: uint, size: uint, user: principal }
)

;; Access control for dispensers
(define-map dispenser-managers
  { dispenser-id: uint, manager: principal }
  { permissions: uint, granted-at: uint }
)

;; public functions
;; Register a new dispenser
(define-public (register-dispenser (location (string-ascii 100)) (security-level uint))
  (let ((dispenser-id (var-get next-dispenser-id)))
    (asserts! (> (len location) u0) ERR_NOT_FOUND)
    (asserts! (<= security-level u3) ERR_INVALID_SIZE)
    (map-set dispensers
      { dispenser-id: dispenser-id }
      {
        owner: tx-sender,
        location: location,
        is-active: true,
        security-level: security-level,
        total-dispensed: u0,
        created-at: burn-block-height
      })
    (var-set next-dispenser-id (+ dispenser-id u1))
    (var-set total-dispensers (+ (var-get total-dispensers) u1))
    (ok dispenser-id))
)

;; Add pins to dispenser inventory
(define-public (restock-dispenser (dispenser-id uint) (size uint) (count uint))
  (begin
    (asserts! (is-some (map-get? dispensers { dispenser-id: dispenser-id })) ERR_NOT_FOUND)
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (is-dispenser-manager dispenser-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> count u0) ERR_INSUFFICIENT_PINS)
    (let ((current-inventory (default-to { count: u0, last-restocked: u0 }
                                        (map-get? pin-inventory { dispenser-id: dispenser-id, size: size }))))
      (map-set pin-inventory
        { dispenser-id: dispenser-id, size: size }
        { count: (+ (get count current-inventory) count),
          last-restocked: burn-block-height })
      (ok true)))
)

;; Dispense pins from a dispenser
(define-public (dispense-pins (dispenser-id uint) (size uint) (count uint))
  (begin
    (asserts! (is-some (map-get? dispensers { dispenser-id: dispenser-id })) ERR_NOT_FOUND)
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (> count u0) ERR_INSUFFICIENT_PINS)
    (let ((dispenser-info (unwrap! (map-get? dispensers { dispenser-id: dispenser-id }) ERR_NOT_FOUND))
          (inventory (unwrap! (map-get? pin-inventory { dispenser-id: dispenser-id, size: size }) ERR_NOT_FOUND)))
      (asserts! (get is-active dispenser-info) ERR_UNAUTHORIZED)
      (asserts! (>= (get count inventory) count) ERR_INSUFFICIENT_PINS)
      (map-set pin-inventory
        { dispenser-id: dispenser-id, size: size }
        (merge inventory { count: (- (get count inventory) count) }))
      (map-set usage-history
        { dispenser-id: dispenser-id, block-height: burn-block-height }
        { pins-dispensed: count, size: size, user: tx-sender })
      (unwrap! (update-usage-stats dispenser-id count) ERR_NOT_FOUND)
      (ok true)))
)

;; Grant manager permissions
(define-public (grant-manager-access (dispenser-id uint) (manager principal) (permissions uint))
  (begin
    (asserts! (is-some (map-get? dispensers { dispenser-id: dispenser-id })) ERR_NOT_FOUND)
    (let ((dispenser-info (unwrap! (map-get? dispensers { dispenser-id: dispenser-id }) ERR_NOT_FOUND)))
      (asserts! (is-eq (get owner dispenser-info) tx-sender) ERR_OWNER_ONLY)
      (map-set dispenser-managers
        { dispenser-id: dispenser-id, manager: manager }
        { permissions: permissions, granted-at: burn-block-height })
      (ok true)))
)

;; Update dispenser status
(define-public (toggle-dispenser-status (dispenser-id uint))
  (begin
    (asserts! (is-dispenser-manager dispenser-id tx-sender) ERR_UNAUTHORIZED)
    (let ((dispenser-info (unwrap! (map-get? dispensers { dispenser-id: dispenser-id }) ERR_NOT_FOUND)))
      (map-set dispensers
        { dispenser-id: dispenser-id }
        (merge dispenser-info { is-active: (not (get is-active dispenser-info)) }))
      (ok true)))
)

;; read only functions
(define-read-only (get-dispenser-info (dispenser-id uint))
  (map-get? dispensers { dispenser-id: dispenser-id })
)

(define-read-only (get-pin-inventory (dispenser-id uint) (size uint))
  (map-get? pin-inventory { dispenser-id: dispenser-id, size: size })
)

(define-read-only (get-usage-history (dispenser-id uint) (block-height-param uint))
  (map-get? usage-history { dispenser-id: dispenser-id, block-height: block-height-param })
)

(define-read-only (get-manager-permissions (dispenser-id uint) (manager principal))
  (map-get? dispenser-managers { dispenser-id: dispenser-id, manager: manager })
)

(define-read-only (get-total-dispensers)
  (var-get total-dispensers)
)

(define-read-only (get-total-pins-dispensed)
  (var-get total-pins-dispensed)
)

(define-read-only (get-next-dispenser-id)
  (var-get next-dispenser-id)
)

;; private functions
(define-private (is-valid-size (size uint))
  (or (is-eq size SIZE_SMALL)
      (or (is-eq size SIZE_MEDIUM)
          (is-eq size SIZE_LARGE)))
)

(define-private (is-dispenser-manager (dispenser-id uint) (user principal))
  (let ((dispenser-info (unwrap! (map-get? dispensers { dispenser-id: dispenser-id }) false))
        (manager-info (map-get? dispenser-managers { dispenser-id: dispenser-id, manager: user })))
    (or (is-eq (get owner dispenser-info) user)
        (is-some manager-info)))
)

(define-private (update-usage-stats (dispenser-id uint) (pins-count uint))
  (begin
    (var-set total-pins-dispensed (+ (var-get total-pins-dispensed) pins-count))
    (map-set dispensers
      { dispenser-id: dispenser-id }
      (merge (unwrap-panic (map-get? dispensers { dispenser-id: dispenser-id }))
             { total-dispensed: (+ (get total-dispensed (unwrap-panic (map-get? dispensers { dispenser-id: dispenser-id }))) pins-count) }))
    (ok true))
)

