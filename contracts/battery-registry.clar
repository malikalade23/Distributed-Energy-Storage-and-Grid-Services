;; Battery Registry Contract
;; Manages registration and tracking of distributed battery storage systems

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-BATTERY-EXISTS (err u101))
(define-constant ERR-BATTERY-NOT-FOUND (err u102))
(define-constant ERR-INVALID-CAPACITY (err u103))
(define-constant ERR-INVALID-SOC (err u104))

;; Data Variables
(define-data-var next-battery-id uint u1)

;; Data Maps
(define-map batteries
  { battery-id: uint }
  {
    owner: principal,
    capacity-kwh: uint,
    max-power-kw: uint,
    location: (string-ascii 100),
    installation-date: uint,
    status: (string-ascii 20),
    total-cycles: uint,
    efficiency-rating: uint
  }
)

(define-map battery-performance
  { battery-id: uint }
  {
    current-soc: uint,
    last-updated: uint,
    total-energy-charged: uint,
    total-energy-discharged: uint,
    average-efficiency: uint,
    maintenance-due: uint
  }
)

(define-map owner-batteries
  { owner: principal }
  { battery-ids: (list 50 uint) }
)

;; Public Functions

;; Register a new battery system
(define-public (register-battery
  (capacity-kwh uint)
  (max-power-kw uint)
  (location (string-ascii 100))
  (efficiency-rating uint))
  (let ((battery-id (var-get next-battery-id)))
    (asserts! (> capacity-kwh u0) ERR-INVALID-CAPACITY)
    (asserts! (> max-power-kw u0) ERR-INVALID-CAPACITY)
    (asserts! (and (>= efficiency-rating u70) (<= efficiency-rating u100)) ERR-INVALID-SOC)

    ;; Create battery record
    (map-set batteries
      { battery-id: battery-id }
      {
        owner: tx-sender,
        capacity-kwh: capacity-kwh,
        max-power-kw: max-power-kw,
        location: location,
        installation-date: block-height,
        status: "active",
        total-cycles: u0,
        efficiency-rating: efficiency-rating
      }
    )

    ;; Initialize performance tracking
    (map-set battery-performance
      { battery-id: battery-id }
      {
        current-soc: u50,
        last-updated: block-height,
        total-energy-charged: u0,
        total-energy-discharged: u0,
        average-efficiency: efficiency-rating,
        maintenance-due: (+ block-height u52560)
      }
    )

    ;; Update owner's battery list
    (let ((current-batteries (default-to (list) (get battery-ids (map-get? owner-batteries { owner: tx-sender })))))
      (map-set owner-batteries
        { owner: tx-sender }
        { battery-ids: (unwrap! (as-max-len? (append current-batteries battery-id) u50) ERR-INVALID-CAPACITY) }
      )
    )

    ;; Increment next ID
    (var-set next-battery-id (+ battery-id u1))
    (ok battery-id)
  )
)

;; Update battery state of charge
(define-public (update-soc (battery-id uint) (new-soc uint))
  (let ((battery (unwrap! (map-get? batteries { battery-id: battery-id }) ERR-BATTERY-NOT-FOUND)))
    (asserts! (is-eq (get owner battery) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-soc u100) ERR-INVALID-SOC)

    (match (map-get? battery-performance { battery-id: battery-id })
      performance
      (map-set battery-performance
        { battery-id: battery-id }
        (merge performance {
          current-soc: new-soc,
          last-updated: block-height
        })
      )
      false
    )
    (ok true)
  )
)

;; Record energy transaction (charge/discharge)
(define-public (record-energy-transaction
  (battery-id uint)
  (energy-kwh uint)
  (is-charging bool))
  (let ((battery (unwrap! (map-get? batteries { battery-id: battery-id }) ERR-BATTERY-NOT-FOUND)))
    (asserts! (is-eq (get owner battery) tx-sender) ERR-NOT-AUTHORIZED)

    (match (map-get? battery-performance { battery-id: battery-id })
      performance
      (let ((new-charged (if is-charging
                           (+ (get total-energy-charged performance) energy-kwh)
                           (get total-energy-charged performance)))
            (new-discharged (if is-charging
                             (get total-energy-discharged performance)
                             (+ (get total-energy-discharged performance) energy-kwh))))
        (map-set battery-performance
          { battery-id: battery-id }
          (merge performance {
            total-energy-charged: new-charged,
            total-energy-discharged: new-discharged,
            last-updated: block-height
          })
        )

        ;; Update cycle count if full cycle completed
        (if (and (not is-charging) (> energy-kwh (/ (get capacity-kwh battery) u2)))
          (map-set batteries
            { battery-id: battery-id }
            (merge battery { total-cycles: (+ (get total-cycles battery) u1) })
          )
          true
        )
      )
      false
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get battery details
(define-read-only (get-battery (battery-id uint))
  (map-get? batteries { battery-id: battery-id })
)

;; Get battery performance
(define-read-only (get-battery-performance (battery-id uint))
  (map-get? battery-performance { battery-id: battery-id })
)

;; Get batteries owned by principal
(define-read-only (get-owner-batteries (owner principal))
  (map-get? owner-batteries { owner: owner })
)

;; Get total registered batteries
(define-read-only (get-total-batteries)
  (- (var-get next-battery-id) u1)
)

;; Check if battery is operational
(define-read-only (is-battery-operational (battery-id uint))
  (match (map-get? batteries { battery-id: battery-id })
    battery (is-eq (get status battery) "active")
    false
  )
)
