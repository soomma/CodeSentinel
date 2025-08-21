;; CodeSentinel - Decentralized Code Quality Assessment Protocol
;; A trustless system for evaluating and certifying software packages through peer review

;; Constants
(define-constant protocol-authority tx-sender)
(define-constant err-artifact-not-found (err u100))
(define-constant err-access-denied (err u101))
(define-constant err-duplicate-assessment (err u102))
(define-constant err-insufficient-collateral (err u103))
(define-constant err-invalid-score-range (err u104))
(define-constant err-minimum-stake-required (err u105))

;; Minimum stake required to become a sentinel (reviewer)
(define-constant minimum-sentinel-stake u500)
(define-constant max-quality-score u10)
(define-constant base-reputation-multiplier u2)

;; Data Variables
(define-data-var last-artifact-index uint u0)
(define-data-var last-assessment-index uint u0)
(define-data-var protocol-total-volume uint u0)

;; Define the structure of a code artifact (package)
(define-map code-artifacts
  { artifact-index: uint }
  {
    creator: principal,
    identifier: (string-ascii 64),
    version-tag: (string-ascii 32),
    quality-score: uint,
    assessment-count: uint,
    timestamp: uint,
    certification-tier: uint
  }
)

;; Define the structure of a quality assessment (review)
(define-map quality-assessments
  { assessment-index: uint }
  {
    artifact-index: uint,
    sentinel: principal,
    quality-rating: uint,
    technical-notes: (string-ascii 512),
    timestamp: uint,
    weight: uint
  }
)

;; Define collateral deposits for sentinels (reviewers)
(define-map sentinel-collateral
  { sentinel: principal }
  { 
    deposited-amount: uint,
    reputation-score: uint,
    total-assessments: uint,
    accuracy-rating: uint
  }
)

;; Track assessment history to prevent duplicate reviews
(define-map assessment-history
  { sentinel: principal, artifact-index: uint }
  { assessed: bool }
)

;; Registry for certified artifacts by tier
(define-map certification-registry
  { tier: uint }
  { artifact-count: uint }
)

;; Submit a new code artifact for assessment
(define-public (register-artifact (identifier (string-ascii 64)) (version-tag (string-ascii 32)))
  (let
    (
      (artifact-index (+ (var-get last-artifact-index) u1))
      (current-timestamp (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (map-set code-artifacts
      { artifact-index: artifact-index }
      {
        creator: tx-sender,
        identifier: identifier,
        version-tag: version-tag,
        quality-score: u0,
        assessment-count: u0,
        timestamp: current-timestamp,
        certification-tier: u0
      }
    )
    (var-set last-artifact-index artifact-index)
    (var-set protocol-total-volume (+ (var-get protocol-total-volume) u1))
    (ok artifact-index)
  )
)

;; Deposit collateral to become a sentinel (reviewer)
(define-public (deposit-sentinel-collateral (amount uint))
  (let
    (
      (current-collateral (default-to 
        { deposited-amount: u0, reputation-score: u100, total-assessments: u0, accuracy-rating: u100 }
        (map-get? sentinel-collateral { sentinel: tx-sender })
      ))
      (new-deposit (+ (get deposited-amount current-collateral) amount))
    )
    (asserts! (>= amount u100) err-insufficient-collateral)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok (map-set sentinel-collateral
      { sentinel: tx-sender }
      (merge current-collateral { deposited-amount: new-deposit })))
  )
)

;; Submit a quality assessment for an artifact
(define-public (submit-assessment 
  (artifact-index uint) 
  (quality-rating uint) 
  (technical-notes (string-ascii 512)))
  (let
    (
      (assessment-index (+ (var-get last-assessment-index) u1))
      (artifact (unwrap! (map-get? code-artifacts { artifact-index: artifact-index }) err-artifact-not-found))
      (sentinel-info (unwrap! (map-get? sentinel-collateral { sentinel: tx-sender }) err-access-denied))
      (current-timestamp (unwrap-panic (get-block-info? time (- block-height u1))))
      (assessment-weight (calculate-assessment-weight (get reputation-score sentinel-info)))
      (existing-assessment (map-get? assessment-history { sentinel: tx-sender, artifact-index: artifact-index }))
    )
    ;; Validations
    (asserts! (>= (get deposited-amount sentinel-info) minimum-sentinel-stake) err-minimum-stake-required)
    (asserts! (and (>= quality-rating u0) (<= quality-rating max-quality-score)) err-invalid-score-range)
    (asserts! (is-none existing-assessment) err-duplicate-assessment)
    
    ;; Record the assessment
    (map-set quality-assessments
      { assessment-index: assessment-index }
      {
        artifact-index: artifact-index,
        sentinel: tx-sender,
        quality-rating: quality-rating,
        technical-notes: technical-notes,
        timestamp: current-timestamp,
        weight: assessment-weight
      }
    )
    
    ;; Mark as assessed to prevent duplicates
    (map-set assessment-history
      { sentinel: tx-sender, artifact-index: artifact-index }
      { assessed: true }
    )
    
    ;; Update sentinel statistics
    (map-set sentinel-collateral
      { sentinel: tx-sender }
      (merge sentinel-info { total-assessments: (+ (get total-assessments sentinel-info) u1) })
    )
    
    (var-set last-assessment-index assessment-index)
    (try! (update-artifact-metrics artifact-index quality-rating assessment-weight))
    (ok assessment-index)
  )
)

;; Calculate assessment weight based on sentinel reputation
(define-private (calculate-assessment-weight (reputation-score uint))
  (if (>= reputation-score u200)
    u3  ;; High reputation = 3x weight
    (if (>= reputation-score u150)
      u2  ;; Medium reputation = 2x weight
      u1  ;; Base reputation = 1x weight
    )
  )
)

;; Update artifact quality metrics and certification tier
(define-private (update-artifact-metrics (artifact-index uint) (quality-rating uint) (weight uint))
  (let
    (
      (artifact (unwrap! (map-get? code-artifacts { artifact-index: artifact-index }) err-artifact-not-found))
      (current-score (get quality-score artifact))
      (current-count (get assessment-count artifact))
      (weighted-rating (* quality-rating weight))
      (new-count (+ current-count weight))
      (new-score (if (> current-count u0)
        (/ (+ (* current-score current-count) weighted-rating) new-count)
        weighted-rating))
      (certification-tier (determine-certification-tier new-score new-count))
    )
    (ok (map-set code-artifacts
      { artifact-index: artifact-index }
      (merge artifact { 
        quality-score: new-score,
        assessment-count: new-count,
        certification-tier: certification-tier
      })))
  )
)

;; Determine certification tier based on quality score and assessment count
(define-private (determine-certification-tier (quality-score uint) (assessment-count uint))
  (if (and (>= quality-score u8) (>= assessment-count u5))
    u3  ;; Platinum tier
    (if (and (>= quality-score u6) (>= assessment-count u3))
      u2  ;; Gold tier
      (if (and (>= quality-score u4) (>= assessment-count u2))
        u1  ;; Silver tier
        u0  ;; Unrated
      )
    )
  )
)

;; Withdraw collateral (with conditions)
(define-public (withdraw-collateral (amount uint))
  (let
    (
      (sentinel-info (unwrap! (map-get? sentinel-collateral { sentinel: tx-sender }) err-access-denied))
      (current-amount (get deposited-amount sentinel-info))
      (remaining-amount (- current-amount amount))
    )
    (asserts! (>= current-amount amount) err-insufficient-collateral)
    (asserts! (>= remaining-amount minimum-sentinel-stake) err-minimum-stake-required)
    
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (ok (map-set sentinel-collateral
      { sentinel: tx-sender }
      (merge sentinel-info { deposited-amount: remaining-amount })))
  )
)

;; Read-only functions
(define-read-only (get-artifact-details (artifact-index uint))
  (map-get? code-artifacts { artifact-index: artifact-index })
)

(define-read-only (get-assessment-details (assessment-index uint))
  (map-get? quality-assessments { assessment-index: assessment-index })
)

(define-read-only (get-sentinel-status (sentinel principal))
  (map-get? sentinel-collateral { sentinel: sentinel })
)

(define-read-only (get-protocol-stats)
  {
    total-artifacts: (var-get last-artifact-index),
    total-assessments: (var-get last-assessment-index),
    protocol-volume: (var-get protocol-total-volume)
  }
)

(define-read-only (check-assessment-eligibility (sentinel principal) (artifact-index uint))
  (let
    (
      (sentinel-info (map-get? sentinel-collateral { sentinel: sentinel }))
      (assessment-exists (map-get? assessment-history { sentinel: sentinel, artifact-index: artifact-index }))
    )
    {
      has-sufficient-stake: (match sentinel-info
        some-info (>= (get deposited-amount some-info) minimum-sentinel-stake)
        false),
      already-assessed: (is-some assessment-exists),
      eligible: (and 
        (match sentinel-info
          some-info (>= (get deposited-amount some-info) minimum-sentinel-stake)
          false)
        (is-none assessment-exists))
    }
  )
)
