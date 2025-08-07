;; Consumer Protection Compliance Contract
;; Ensures moving companies follow fair business practices and pricing disclosure

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-COMPANY-NOT-FOUND (err u301))
(define-constant ERR-COMPLAINT-NOT-FOUND (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-ALREADY-RESOLVED (err u304))
(define-constant ERR-INVALID-RATING (err u305))

;; Data Variables
(define-data-var next-complaint-id uint u1)
(define-data-var next-audit-id uint u1)

;; Data Maps
(define-map company-compliance
  { company-principal: principal }
  {
    pricing-disclosure-compliant: bool,
    fair-practices-rating: uint,
    total-complaints: uint,
    resolved-complaints: uint,
    compliance-score: uint,
    last-audit-date: uint,
    violations: uint,
    compliance-status: (string-ascii 20)
  }
)

(define-map consumer-complaints
  { complaint-id: uint }
  {
    complainant: principal,
    company-principal: principal,
    complaint-type: (string-ascii 50),
    description: (string-ascii 500),
    filed-date: uint,
    resolution-date: (optional uint),
    status: (string-ascii 20),
    resolution-notes: (optional (string-ascii 300)),
    severity: uint
  }
)

(define-map compliance-audits
  { audit-id: uint }
  {
    company-principal: principal,
    auditor: principal,
    audit-date: uint,
    pricing-compliance: bool,
    practice-compliance: bool,
    documentation-score: uint,
    overall-score: uint,
    audit-notes: (string-ascii 500),
    violations-found: uint
  }
)

(define-map regulators
  { regulator: principal }
  { authorized: bool }
)

;; Initialize contract owner as regulator
(map-set regulators { regulator: CONTRACT-OWNER } { authorized: true })

;; Private Functions
(define-private (is-regulator (caller principal))
  (default-to false (get authorized (map-get? regulators { regulator: caller })))
)

(define-private (calculate-compliance-score (fair-practices uint) (complaints uint) (violations uint))
  (let
    (
      (base-score u100)
      (complaint-penalty (* complaints u5))
      (violation-penalty (* violations u10))
      (practice-bonus (if (>= fair-practices u8) u10 u0))
    )
    (if (>= base-score (+ complaint-penalty violation-penalty))
      (+ (- base-score complaint-penalty violation-penalty) practice-bonus)
      u0
    )
  )
)

;; Public Functions

;; Add authorized regulator
(define-public (add-regulator (new-regulator principal))
  (begin
    (asserts! (is-regulator tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-set regulators { regulator: new-regulator } { authorized: true }))
  )
)

;; Initialize company compliance record
(define-public (initialize-compliance-record)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-none (map-get? company-compliance { company-principal: tx-sender })) ERR-COMPANY-NOT-FOUND)

    (map-set company-compliance
      { company-principal: tx-sender }
      {
        pricing-disclosure-compliant: false,
        fair-practices-rating: u5,
        total-complaints: u0,
        resolved-complaints: u0,
        compliance-score: u50,
        last-audit-date: u0,
        violations: u0,
        compliance-status: "PENDING"
      }
    )
    (ok true)
  )
)

;; File consumer complaint
(define-public (file-complaint
  (company-principal principal)
  (complaint-type (string-ascii 50))
  (description (string-ascii 500))
  (severity uint))
  (let
    (
      (current-complaint-id (var-get next-complaint-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (company-data (unwrap! (map-get? company-compliance { company-principal: company-principal }) ERR-COMPANY-NOT-FOUND))
    )
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= severity u1) (<= severity u5)) ERR-INVALID-RATING)

    ;; Create complaint record
    (map-set consumer-complaints
      { complaint-id: current-complaint-id }
      {
        complainant: tx-sender,
        company-principal: company-principal,
        complaint-type: complaint-type,
        description: description,
        filed-date: current-time,
        resolution-date: none,
        status: "OPEN",
        resolution-notes: none,
        severity: severity
      }
    )

    ;; Update company complaint count
    (map-set company-compliance
      { company-principal: company-principal }
      (merge company-data {
        total-complaints: (+ (get total-complaints company-data) u1),
        compliance-score: (calculate-compliance-score
          (get fair-practices-rating company-data)
          (+ (get total-complaints company-data) u1)
          (get violations company-data))
      })
    )

    (var-set next-complaint-id (+ current-complaint-id u1))
    (ok current-complaint-id)
  )
)

;; Resolve complaint (regulator only)
(define-public (resolve-complaint
  (complaint-id uint)
  (resolution-notes (string-ascii 300)))
  (let
    (
      (complaint-data (unwrap! (map-get? consumer-complaints { complaint-id: complaint-id }) ERR-COMPLAINT-NOT-FOUND))
      (company-principal (get company-principal complaint-data))
      (company-data (unwrap! (map-get? company-compliance { company-principal: company-principal }) ERR-COMPANY-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-regulator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status complaint-data) "OPEN") ERR-ALREADY-RESOLVED)

    ;; Update complaint record
    (map-set consumer-complaints
      { complaint-id: complaint-id }
      (merge complaint-data {
        resolution-date: (some current-time),
        status: "RESOLVED",
        resolution-notes: (some resolution-notes)
      })
    )

    ;; Update company resolved complaint count
    (map-set company-compliance
      { company-principal: company-principal }
      (merge company-data {
        resolved-complaints: (+ (get resolved-complaints company-data) u1)
      })
    )

    (ok true)
  )
)

;; Conduct compliance audit (regulator only)
(define-public (conduct-audit
  (company-principal principal)
  (pricing-compliance bool)
  (practice-compliance bool)
  (documentation-score uint)
  (audit-notes (string-ascii 500))
  (violations-found uint))
  (let
    (
      (current-audit-id (var-get next-audit-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (company-data (unwrap! (map-get? company-compliance { company-principal: company-principal }) ERR-COMPANY-NOT-FOUND))
      (overall-score (/ (+ documentation-score (if pricing-compliance u10 u0) (if practice-compliance u10 u0)) u3))
      (new-compliance-score (calculate-compliance-score
        overall-score
        (get total-complaints company-data)
        (+ (get violations company-data) violations-found)))
    )
    (asserts! (is-regulator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= documentation-score u10) ERR-INVALID-RATING)

    ;; Create audit record
    (map-set compliance-audits
      { audit-id: current-audit-id }
      {
        company-principal: company-principal,
        auditor: tx-sender,
        audit-date: current-time,
        pricing-compliance: pricing-compliance,
        practice-compliance: practice-compliance,
        documentation-score: documentation-score,
        overall-score: overall-score,
        audit-notes: audit-notes,
        violations-found: violations-found
      }
    )

    ;; Update company compliance record
    (map-set company-compliance
      { company-principal: company-principal }
      (merge company-data {
        pricing-disclosure-compliant: pricing-compliance,
        fair-practices-rating: overall-score,
        last-audit-date: current-time,
        violations: (+ (get violations company-data) violations-found),
        compliance-score: new-compliance-score,
        compliance-status: (if (>= new-compliance-score u70) "COMPLIANT" "NON-COMPLIANT")
      })
    )

    (var-set next-audit-id (+ current-audit-id u1))
    (ok current-audit-id)
  )
)

;; Update pricing disclosure compliance (company self-report)
(define-public (update-pricing-disclosure (is-compliant bool))
  (let
    (
      (company-data (unwrap! (map-get? company-compliance { company-principal: tx-sender }) ERR-COMPANY-NOT-FOUND))
    )
    (map-set company-compliance
      { company-principal: tx-sender }
      (merge company-data { pricing-disclosure-compliant: is-compliant })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get company compliance information
(define-read-only (get-compliance-info (company-principal principal))
  (map-get? company-compliance { company-principal: company-principal })
)

;; Get complaint details
(define-read-only (get-complaint-info (complaint-id uint))
  (map-get? consumer-complaints { complaint-id: complaint-id })
)

;; Get audit details
(define-read-only (get-audit-info (audit-id uint))
  (map-get? compliance-audits { audit-id: audit-id })
)

;; Check if company is compliant
(define-read-only (is-company-compliant (company-principal principal))
  (match (map-get? company-compliance { company-principal: company-principal })
    company-data (is-eq (get compliance-status company-data) "COMPLIANT")
    false
  )
)

;; Get company compliance score
(define-read-only (get-compliance-score (company-principal principal))
  (match (map-get? company-compliance { company-principal: company-principal })
    company-data (get compliance-score company-data)
    u0
  )
)

;; Get complaint resolution rate
(define-read-only (get-resolution-rate (company-principal principal))
  (match (map-get? company-compliance { company-principal: company-principal })
    company-data
      (let
        (
          (total (get total-complaints company-data))
          (resolved (get resolved-complaints company-data))
        )
        (if (is-eq total u0)
          u100
          (/ (* resolved u100) total)
        )
      )
    u0
  )
)
