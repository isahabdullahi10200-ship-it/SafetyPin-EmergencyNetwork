;; title: supply-management-monitor
;; version: 1.0.0
;; summary: Monitor pin stock levels by size and coordinate restocking based on usage patterns
;; description: Monitoring and analytics contract for supply chain management and predictive restocking

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u200))
(define-constant ERR_NOT_FOUND (err u201))
(define-constant ERR_INVALID_THRESHOLD (err u202))
(define-constant ERR_UNAUTHORIZED (err u203))
(define-constant ERR_ALREADY_EXISTS (err u204))
(define-constant ERR_INVALID_SIZE (err u205))

;; Pin sizes
(define-constant SIZE_SMALL u0)
(define-constant SIZE_MEDIUM u1)
(define-constant SIZE_LARGE u2)

;; Alert levels
(define-constant ALERT_LOW u1)
(define-constant ALERT_CRITICAL u2)
(define-constant ALERT_EMPTY u3)

;; data vars
(define-data-var total-supply-requests uint u0)
(define-data-var total-restocks-completed uint u0)
(define-data-var monitoring-enabled bool true)
(define-data-var global-low-threshold uint u10)
(define-data-var global-critical-threshold uint u5)

;; data maps
;; Supply monitoring thresholds per dispenser
(define-map supply-thresholds
  { dispenser-id: uint, size: uint }
  { low-threshold: uint, critical-threshold: uint, auto-reorder: bool }
)

;; Usage analytics and patterns
(define-map usage-analytics
  { dispenser-id: uint, size: uint, period: uint }
  {
    total-dispensed: uint,
    avg-daily-usage: uint,
    peak-usage-day: uint,
    predicted-depletion: uint,
    last-updated: uint
  }
)

;; Supply requests and coordination
(define-map supply-requests
  { request-id: uint }
  {
    dispenser-id: uint,
    size: uint,
    quantity-requested: uint,
    priority-level: uint,
    requested-by: principal,
    status: uint,
    created-at: uint,
    fulfilled-at: uint
  }
)

;; Supplier information
(define-map suppliers
  { supplier-id: uint }
  {
    name: (string-ascii 50),
    contact: (string-ascii 100),
    reliability-score: uint,
    is-active: bool,
    specialties: uint,
    registered-at: uint
  }
)

;; Alert history
(define-map alert-history
  { alert-id: uint }
  {
    dispenser-id: uint,
    size: uint,
    alert-level: uint,
    current-stock: uint,
    threshold: uint,
    created-at: uint,
    resolved-at: uint
  }
)

;; Next IDs
(define-data-var next-request-id uint u1)
(define-data-var next-supplier-id uint u1)
(define-data-var next-alert-id uint u1)

;; public functions
;; Set supply thresholds for a specific dispenser and pin size
(define-public (set-supply-thresholds (dispenser-id uint) (size uint) (low-threshold uint) (critical-threshold uint) (auto-reorder bool))
  (begin
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (> low-threshold critical-threshold) ERR_INVALID_THRESHOLD)
    (asserts! (> critical-threshold u0) ERR_INVALID_THRESHOLD)
    (map-set supply-thresholds
      { dispenser-id: dispenser-id, size: size }
      { low-threshold: low-threshold, critical-threshold: critical-threshold, auto-reorder: auto-reorder })
    (ok true))
)

;; Create supply request
(define-public (create-supply-request (dispenser-id uint) (size uint) (quantity uint) (priority uint))
  (let ((request-id (var-get next-request-id)))
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (> quantity u0) ERR_INVALID_THRESHOLD)
    (asserts! (<= priority u3) ERR_INVALID_THRESHOLD)
    (map-set supply-requests
      { request-id: request-id }
      {
        dispenser-id: dispenser-id,
        size: size,
        quantity-requested: quantity,
        priority-level: priority,
        requested-by: tx-sender,
        status: u0,
        created-at: burn-block-height,
        fulfilled-at: u0
      })
    (var-set next-request-id (+ request-id u1))
    (var-set total-supply-requests (+ (var-get total-supply-requests) u1))
    (ok request-id))
)

;; Update supply request status
(define-public (update-request-status (request-id uint) (status uint))
  (let ((request-info (unwrap! (map-get? supply-requests { request-id: request-id }) ERR_NOT_FOUND)))
    (asserts! (<= status u3) ERR_INVALID_THRESHOLD)
    (map-set supply-requests
      { request-id: request-id }
      (merge request-info 
             { status: status, 
               fulfilled-at: (if (is-eq status u2) burn-block-height (get fulfilled-at request-info)) }))
    (if (is-eq status u2)
      (var-set total-restocks-completed (+ (var-get total-restocks-completed) u1))
      true)
    (ok true))
)

;; Register new supplier
(define-public (register-supplier (name (string-ascii 50)) (contact (string-ascii 100)) (specialties uint))
  (let ((supplier-id (var-get next-supplier-id)))
    (asserts! (> (len name) u0) ERR_NOT_FOUND)
    (asserts! (> (len contact) u0) ERR_NOT_FOUND)
    (map-set suppliers
      { supplier-id: supplier-id }
      {
        name: name,
        contact: contact,
        reliability-score: u5,
        is-active: true,
        specialties: specialties,
        registered-at: burn-block-height
      })
    (var-set next-supplier-id (+ supplier-id u1))
    (ok supplier-id))
)

;; Update usage analytics
(define-public (update-usage-analytics (dispenser-id uint) (size uint) (period uint) (dispensed-amount uint) (avg-daily uint))
  (begin
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (> dispensed-amount u0) ERR_INVALID_THRESHOLD)
    (let ((predicted-days (if (> avg-daily u0) (/ dispensed-amount avg-daily) u0)))
      (map-set usage-analytics
        { dispenser-id: dispenser-id, size: size, period: period }
        {
          total-dispensed: dispensed-amount,
          avg-daily-usage: avg-daily,
          peak-usage-day: (get-peak-usage-day dispenser-id size period),
          predicted-depletion: (+ burn-block-height (* predicted-days u144)),
          last-updated: burn-block-height
        })
      (unwrap! (check-and-create-alert dispenser-id size) ERR_NOT_FOUND)
      (ok true)))
)

;; Create alert for low stock
(define-public (create-stock-alert (dispenser-id uint) (size uint) (alert-level uint) (current-stock uint) (threshold uint))
  (let ((alert-id (var-get next-alert-id)))
    (asserts! (is-valid-size size) ERR_INVALID_SIZE)
    (asserts! (<= alert-level u3) ERR_INVALID_THRESHOLD)
    (map-set alert-history
      { alert-id: alert-id }
      {
        dispenser-id: dispenser-id,
        size: size,
        alert-level: alert-level,
        current-stock: current-stock,
        threshold: threshold,
        created-at: burn-block-height,
        resolved-at: u0
      })
    (var-set next-alert-id (+ alert-id u1))
    (ok alert-id))
)

;; Update supplier reliability
(define-public (update-supplier-reliability (supplier-id uint) (new-score uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (<= new-score u10) ERR_INVALID_THRESHOLD)
    (let ((supplier-info (unwrap! (map-get? suppliers { supplier-id: supplier-id }) ERR_NOT_FOUND)))
      (map-set suppliers
        { supplier-id: supplier-id }
        (merge supplier-info { reliability-score: new-score }))
      (ok true)))
)

;; read only functions
(define-read-only (get-supply-thresholds (dispenser-id uint) (size uint))
  (map-get? supply-thresholds { dispenser-id: dispenser-id, size: size })
)

(define-read-only (get-usage-analytics (dispenser-id uint) (size uint) (period uint))
  (map-get? usage-analytics { dispenser-id: dispenser-id, size: size, period: period })
)

(define-read-only (get-supply-request (request-id uint))
  (map-get? supply-requests { request-id: request-id })
)

(define-read-only (get-supplier-info (supplier-id uint))
  (map-get? suppliers { supplier-id: supplier-id })
)

(define-read-only (get-alert-info (alert-id uint))
  (map-get? alert-history { alert-id: alert-id })
)

(define-read-only (get-total-supply-requests)
  (var-get total-supply-requests)
)

(define-read-only (get-total-restocks-completed)
  (var-get total-restocks-completed)
)

(define-read-only (is-monitoring-enabled)
  (var-get monitoring-enabled)
)

(define-read-only (get-global-thresholds)
  { low: (var-get global-low-threshold), critical: (var-get global-critical-threshold) }
)

;; private functions
(define-private (is-valid-size (size uint))
  (or (is-eq size SIZE_SMALL)
      (or (is-eq size SIZE_MEDIUM)
          (is-eq size SIZE_LARGE)))
)

(define-private (get-peak-usage-day (dispenser-id uint) (size uint) (period uint))
  ;; Simplified peak usage calculation - would need more complex logic in real implementation
  (+ period u1)
)

(define-private (check-and-create-alert (dispenser-id uint) (size uint))
  (let ((thresholds (default-to 
                      { low-threshold: (var-get global-low-threshold), 
                        critical-threshold: (var-get global-critical-threshold), 
                        auto-reorder: false }
                      (map-get? supply-thresholds { dispenser-id: dispenser-id, size: size }))))
    ;; This would check current inventory and create alerts if needed
    ;; For simplicity, always returning ok true
    (ok true))
)

