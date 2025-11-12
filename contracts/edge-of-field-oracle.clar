;; Edge-of-Field Oracle Contract
;; Manages monitoring stations, sensor data, and phosphorus reduction credit generation

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-STATION-NOT-FOUND (err u101))
(define-constant ERR-STATION-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-MEASUREMENT (err u103))
(define-constant ERR-INVALID-STATION-TYPE (err u104))
(define-constant ERR-STATION-NOT-ACTIVE (err u105))
(define-constant ERR-LAB-NOT-VERIFIED (err u106))
(define-constant ERR-INVALID-TIMESTAMP (err u107))
(define-constant ERR-MEASUREMENT-TOO-OLD (err u108))

;; Data Variables
(define-data-var station-count uint u0)
(define-data-var measurement-count uint u0)
(define-data-var total-credits-generated uint u0)
(define-data-var minimum-measurement-interval uint u3600) ;; 1 hour in seconds

;; Data Maps
(define-map monitoring-stations
  { station-id: (string-ascii 64) }
  {
    owner: principal,
    latitude: uint,
    longitude: uint,
    station-type: (string-ascii 32),
    active: bool,
    created-at: uint,
    total-measurements: uint,
    last-measurement-time: uint
  }
)

(define-map sensor-measurements
  { measurement-id: uint }
  {
    station-id: (string-ascii 64),
    phosphorus-load: uint,
    timestamp: uint,
    verified: bool,
    lab-attestation: (optional (string-ascii 128)),
    credits-generated: uint,
    recorder: principal
  }
)

(define-map verified-labs
  { lab-id: (string-ascii 64) }
  {
    name: (string-ascii 128),
    verified: bool,
    certification-date: uint
  }
)

(define-map station-credits
  { station-id: (string-ascii 64) }
  { total-credits: uint }
)

(define-map user-credits
  { owner: principal }
  { total-credits: uint }
)

;; Private Functions
(define-private (is-valid-station-type (station-type (string-ascii 32)))
  (or
    (is-eq station-type "tile-drain")
    (or
      (is-eq station-type "grab-sample")
      (or
        (is-eq station-type "continuous-monitor")
        (is-eq station-type "composite-sampler")
      )
    )
  )
)

(define-private (calculate-credits (phosphorus-load uint) (station-type (string-ascii 32)))
  (let
    (
      (base-credit phosphorus-load)
      (multiplier (if (is-eq station-type "continuous-monitor") u120 u100))
    )
    (/ (* base-credit multiplier) u100)
  )
)

(define-private (is-measurement-interval-valid (last-time uint) (current-time uint))
  (>= (- current-time last-time) (var-get minimum-measurement-interval))
)

;; Read-only Functions
(define-read-only (get-station-info (station-id (string-ascii 64)))
  (map-get? monitoring-stations { station-id: station-id })
)

(define-read-only (get-measurement-info (measurement-id uint))
  (map-get? sensor-measurements { measurement-id: measurement-id })
)

(define-read-only (get-station-credits (station-id (string-ascii 64)))
  (default-to
    { total-credits: u0 }
    (map-get? station-credits { station-id: station-id })
  )
)

(define-read-only (get-user-credits (owner principal))
  (default-to
    { total-credits: u0 }
    (map-get? user-credits { owner: owner })
  )
)

(define-read-only (get-station-count)
  (var-get station-count)
)

(define-read-only (get-measurement-count)
  (var-get measurement-count)
)

(define-read-only (get-total-credits-generated)
  (var-get total-credits-generated)
)

(define-read-only (is-lab-verified (lab-id (string-ascii 64)))
  (match (map-get? verified-labs { lab-id: lab-id })
    lab-info (get verified lab-info)
    false
  )
)

(define-read-only (get-minimum-measurement-interval)
  (var-get minimum-measurement-interval)
)

;; Public Functions
(define-public (register-station
    (station-id (string-ascii 64))
    (latitude uint)
    (longitude uint)
    (station-type (string-ascii 32))
  )
  (let
    (
      (existing-station (map-get? monitoring-stations { station-id: station-id }))
    )
    (asserts! (is-none existing-station) ERR-STATION-ALREADY-EXISTS)
    (asserts! (is-valid-station-type station-type) ERR-INVALID-STATION-TYPE)
    (map-set monitoring-stations
      { station-id: station-id }
      {
        owner: tx-sender,
        latitude: latitude,
        longitude: longitude,
        station-type: station-type,
        active: true,
        created-at: stacks-block-height,
        total-measurements: u0,
        last-measurement-time: u0
      }
    )
    (map-set station-credits
      { station-id: station-id }
      { total-credits: u0 }
    )
    (var-set station-count (+ (var-get station-count) u1))
    (ok station-id)
  )
)

(define-public (submit-measurement
    (station-id (string-ascii 64))
    (phosphorus-load uint)
    (timestamp uint)
    (lab-attestation (optional (string-ascii 128)))
  )
  (let
    (
      (station (unwrap! (map-get? monitoring-stations { station-id: station-id }) ERR-STATION-NOT-FOUND))
      (measurement-id (+ (var-get measurement-count) u1))
      (last-time (get last-measurement-time station))
      (credits (calculate-credits phosphorus-load (get station-type station)))
      (current-credits (get total-credits (get-station-credits station-id)))
      (user-current-credits (get total-credits (get-user-credits tx-sender)))
    )
    (asserts! (get active station) ERR-STATION-NOT-ACTIVE)
    (asserts! (> phosphorus-load u0) ERR-INVALID-MEASUREMENT)
    (asserts! (> timestamp last-time) ERR-INVALID-TIMESTAMP)
    (asserts! (is-measurement-interval-valid last-time timestamp) ERR-MEASUREMENT-TOO-OLD)
    (map-set sensor-measurements
      { measurement-id: measurement-id }
      {
        station-id: station-id,
        phosphorus-load: phosphorus-load,
        timestamp: timestamp,
        verified: (is-some lab-attestation),
        lab-attestation: lab-attestation,
        credits-generated: credits,
        recorder: tx-sender
      }
    )
    (map-set monitoring-stations
      { station-id: station-id }
      (merge station {
        total-measurements: (+ (get total-measurements station) u1),
        last-measurement-time: timestamp
      })
    )
    (map-set station-credits
      { station-id: station-id }
      { total-credits: (+ current-credits credits) }
    )
    (map-set user-credits
      { owner: tx-sender }
      { total-credits: (+ user-current-credits credits) }
    )
    (var-set measurement-count measurement-id)
    (var-set total-credits-generated (+ (var-get total-credits-generated) credits))
    (ok measurement-id)
  )
)

(define-public (deactivate-station (station-id (string-ascii 64)))
  (let
    (
      (station (unwrap! (map-get? monitoring-stations { station-id: station-id }) ERR-STATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner station)) ERR-NOT-AUTHORIZED)
    (map-set monitoring-stations
      { station-id: station-id }
      (merge station { active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-station (station-id (string-ascii 64)))
  (let
    (
      (station (unwrap! (map-get? monitoring-stations { station-id: station-id }) ERR-STATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner station)) ERR-NOT-AUTHORIZED)
    (map-set monitoring-stations
      { station-id: station-id }
      (merge station { active: true })
    )
    (ok true)
  )
)

(define-public (register-verified-lab
    (lab-id (string-ascii 64))
    (name (string-ascii 128))
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set verified-labs
      { lab-id: lab-id }
      {
        name: name,
        verified: true,
        certification-date: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (set-minimum-measurement-interval (interval uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set minimum-measurement-interval interval)
    (ok true)
  )
)

;; title: edge-of-field-oracle
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

