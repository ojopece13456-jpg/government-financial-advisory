;; Government Financial Advisory Platform
;; Fiscal management system for budget analysis, revenue forecasting, debt management, and financial policy

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))

(define-map budget-analyses
  { analysis-id: uint }
  {
    fiscal-year: uint,
    jurisdiction: (string-utf8 100),
    total-budget: uint,
    expenditures: uint,
    surplus-deficit: int,
    analyst: principal,
    status: (string-ascii 20),
    analysis-date: uint
  }
)

(define-map revenue-forecasts
  { forecast-id: uint }
  {
    fiscal-year: uint,
    jurisdiction: (string-utf8 100),
    projected-revenue: uint,
    revenue-sources: (string-utf8 200),
    confidence-level: (string-ascii 10),
    forecaster: principal,
    created-date: uint
  }
)

(define-map debt-instruments
  { debt-id: uint }
  {
    jurisdiction: (string-utf8 100),
    instrument-type: (string-ascii 30),
    principal-amount: uint,
    interest-rate: uint,
    maturity-date: uint,
    status: (string-ascii 20),
    manager: principal
  }
)

(define-map financial-policies
  { policy-id: uint }
  {
    title: (string-utf8 200),
    jurisdiction: (string-utf8 100),
    policy-type: (string-ascii 30),
    adoption-date: uint,
    review-date: uint,
    status: (string-ascii 20),
    author: principal
  }
)

(define-data-var analysis-nonce uint u0)
(define-data-var forecast-nonce uint u0)
(define-data-var debt-nonce uint u0)
(define-data-var policy-nonce uint u0)

(define-read-only (get-budget-analysis (analysis-id uint))
  (map-get? budget-analyses { analysis-id: analysis-id })
)

(define-read-only (get-revenue-forecast (forecast-id uint))
  (map-get? revenue-forecasts { forecast-id: forecast-id })
)

(define-read-only (get-debt-instrument (debt-id uint))
  (map-get? debt-instruments { debt-id: debt-id })
)

(define-read-only (get-financial-policy (policy-id uint))
  (map-get? financial-policies { policy-id: policy-id })
)

(define-public (create-budget-analysis
  (fiscal-year uint)
  (jurisdiction (string-utf8 100))
  (total-budget uint)
  (expenditures uint)
  (surplus-deficit int))
  (let
    ((analysis-id (+ (var-get analysis-nonce) u1)))
    (asserts! (> total-budget u0) err-invalid-amount)
    (map-set budget-analyses
      { analysis-id: analysis-id }
      {
        fiscal-year: fiscal-year,
        jurisdiction: jurisdiction,
        total-budget: total-budget,
        expenditures: expenditures,
        surplus-deficit: surplus-deficit,
        analyst: tx-sender,
        status: "draft",
        analysis-date: stacks-block-height
      }
    )
    (var-set analysis-nonce analysis-id)
    (ok analysis-id)
  )
)

(define-public (update-analysis-status (analysis-id uint) (new-status (string-ascii 20)))
  (let
    ((analysis (unwrap! (get-budget-analysis analysis-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get analyst analysis))) err-unauthorized)
    (map-set budget-analyses
      { analysis-id: analysis-id }
      (merge analysis { status: new-status })
    )
    (ok true)
  )
)

(define-public (submit-revenue-forecast
  (fiscal-year uint)
  (jurisdiction (string-utf8 100))
  (projected-revenue uint)
  (revenue-sources (string-utf8 200))
  (confidence-level (string-ascii 10)))
  (let
    ((forecast-id (+ (var-get forecast-nonce) u1)))
    (asserts! (> projected-revenue u0) err-invalid-amount)
    (map-set revenue-forecasts
      { forecast-id: forecast-id }
      {
        fiscal-year: fiscal-year,
        jurisdiction: jurisdiction,
        projected-revenue: projected-revenue,
        revenue-sources: revenue-sources,
        confidence-level: confidence-level,
        forecaster: tx-sender,
        created-date: stacks-block-height
      }
    )
    (var-set forecast-nonce forecast-id)
    (ok forecast-id)
  )
)

(define-public (register-debt-instrument
  (jurisdiction (string-utf8 100))
  (instrument-type (string-ascii 30))
  (principal-amount uint)
  (interest-rate uint)
  (maturity-date uint))
  (let
    ((debt-id (+ (var-get debt-nonce) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> principal-amount u0) err-invalid-amount)
    (map-set debt-instruments
      { debt-id: debt-id }
      {
        jurisdiction: jurisdiction,
        instrument-type: instrument-type,
        principal-amount: principal-amount,
        interest-rate: interest-rate,
        maturity-date: maturity-date,
        status: "active",
        manager: tx-sender
      }
    )
    (var-set debt-nonce debt-id)
    (ok debt-id)
  )
)

(define-public (update-debt-status (debt-id uint) (new-status (string-ascii 20)))
  (let
    ((debt (unwrap! (get-debt-instrument debt-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager debt))) err-unauthorized)
    (map-set debt-instruments
      { debt-id: debt-id }
      (merge debt { status: new-status })
    )
    (ok true)
  )
)

(define-public (create-financial-policy
  (title (string-utf8 200))
  (jurisdiction (string-utf8 100))
  (policy-type (string-ascii 30))
  (review-date uint))
  (let
    ((policy-id (+ (var-get policy-nonce) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set financial-policies
      { policy-id: policy-id }
      {
        title: title,
        jurisdiction: jurisdiction,
        policy-type: policy-type,
        adoption-date: stacks-block-height,
        review-date: review-date,
        status: "active",
        author: tx-sender
      }
    )
    (var-set policy-nonce policy-id)
    (ok policy-id)
  )
)

(define-public (update-policy-status (policy-id uint) (new-status (string-ascii 20)))
  (let
    ((policy (unwrap! (get-financial-policy policy-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get author policy))) err-unauthorized)
    (map-set financial-policies
      { policy-id: policy-id }
      (merge policy { status: new-status })
    )
    (ok true)
  )
)

