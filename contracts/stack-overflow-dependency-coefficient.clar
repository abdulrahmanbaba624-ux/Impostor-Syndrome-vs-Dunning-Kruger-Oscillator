;; title: stack-overflow-dependency-coefficient
;; version: 1.0.0
;; summary: Tracks the true authorship breakdown of code
;; description: Measures code authorship: you (30%), Stack Overflow (40%), AI (20%), prayers (10%)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-percentage (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-unauthorized (err u105))

;; Percentage constants for validation
(define-constant max-percentage u100)
(define-constant min-percentage u0)

;; Data Variables
(define-data-var total-projects uint u0)
(define-data-var total-developers uint u0)

;; Data structure for code authorship breakdown
(define-map authorship-records
  { developer: principal, project-id: uint }
  {
    original-work: uint,
    stackoverflow-contribution: uint,
    ai-assistance: uint,
    prayers-and-luck: uint,
    timestamp: uint,
    is-active: bool
  }
)

;; Track developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-projects: uint,
    average-original: uint,
    average-stackoverflow: uint,
    average-ai: uint,
    average-prayers: uint,
    last-updated: uint
  }
)

;; Track project metadata
(define-map project-registry
  { project-id: uint }
  {
    creator: principal,
    name: (string-ascii 50),
    created-at: uint,
    total-contributors: uint
  }
)

;; Map to track if developer has registered
(define-map developer-registry
  { developer: principal }
  { registered: bool, registration-time: uint }
)

;; Private Functions

;; Validate that percentages add up to 100
(define-private (validate-percentages (original uint) (stackoverflow uint) (ai uint) (prayers uint))
  (let
    (
      (total (+ (+ original stackoverflow) (+ ai prayers)))
    )
    (and
      (is-eq total u100)
      (<= original max-percentage)
      (>= original min-percentage)
      (<= stackoverflow max-percentage)
      (>= stackoverflow min-percentage)
      (<= ai max-percentage)
      (>= ai min-percentage)
      (<= prayers max-percentage)
      (>= prayers min-percentage)
    )
  )
)

;; Calculate average for a developer
(define-private (calculate-average (total uint) (count uint))
  (if (is-eq count u0)
    u0
    (/ total count)
  )
)

;; Update developer statistics
(define-private (update-developer-statistics (developer principal) (original uint) (stackoverflow uint) (ai uint) (prayers uint))
  (let
    (
      (current-stats (default-to
        { total-projects: u0, average-original: u0, average-stackoverflow: u0, average-ai: u0, average-prayers: u0, last-updated: u0 }
        (map-get? developer-stats { developer: developer })
      ))
      (new-project-count (+ (get total-projects current-stats) u1))
      (new-avg-original (calculate-average (+ (* (get average-original current-stats) (get total-projects current-stats)) original) new-project-count))
      (new-avg-stackoverflow (calculate-average (+ (* (get average-stackoverflow current-stats) (get total-projects current-stats)) stackoverflow) new-project-count))
      (new-avg-ai (calculate-average (+ (* (get average-ai current-stats) (get total-projects current-stats)) ai) new-project-count))
      (new-avg-prayers (calculate-average (+ (* (get average-prayers current-stats) (get total-projects current-stats)) prayers) new-project-count))
    )
    (map-set developer-stats
      { developer: developer }
      {
        total-projects: new-project-count,
        average-original: new-avg-original,
        average-stackoverflow: new-avg-stackoverflow,
        average-ai: new-avg-ai,
        average-prayers: new-avg-prayers,
        last-updated: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Register a new developer
(define-public (register-developer)
  (let
    (
      (developer tx-sender)
    )
    (if (is-some (map-get? developer-registry { developer: developer }))
      err-already-exists
      (begin
        (map-set developer-registry
          { developer: developer }
          { registered: true, registration-time: stacks-block-height }
        )
        (var-set total-developers (+ (var-get total-developers) u1))
        (ok true)
      )
    )
  )
)

;; Record code authorship breakdown for a project
(define-public (record-authorship (project-id uint) (original uint) (stackoverflow uint) (ai uint) (prayers uint) (project-name (string-ascii 50)))
  (let
    (
      (developer tx-sender)
    )
    (asserts! (validate-percentages original stackoverflow ai prayers) err-invalid-percentage)
    (asserts! (is-some (map-get? developer-registry { developer: developer })) err-unauthorized)
    (asserts! (is-none (map-get? authorship-records { developer: developer, project-id: project-id })) err-already-exists)
    
    ;; Record authorship
    (map-set authorship-records
      { developer: developer, project-id: project-id }
      {
        original-work: original,
        stackoverflow-contribution: stackoverflow,
        ai-assistance: ai,
        prayers-and-luck: prayers,
        timestamp: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Register project if it doesn't exist
    (if (is-none (map-get? project-registry { project-id: project-id }))
      (begin
        (map-set project-registry
          { project-id: project-id }
          {
            creator: developer,
            name: project-name,
            created-at: stacks-block-height,
            total-contributors: u1
          }
        )
        (var-set total-projects (+ (var-get total-projects) u1))
      )
      true
    )
    
    ;; Update developer statistics
    (update-developer-statistics developer original stackoverflow ai prayers)
    (ok true)
  )
)

;; Update existing authorship record
(define-public (update-authorship (project-id uint) (original uint) (stackoverflow uint) (ai uint) (prayers uint))
  (let
    (
      (developer tx-sender)
      (existing-record (map-get? authorship-records { developer: developer, project-id: project-id }))
    )
    (asserts! (validate-percentages original stackoverflow ai prayers) err-invalid-percentage)
    (asserts! (is-some existing-record) err-not-found)
    
    (map-set authorship-records
      { developer: developer, project-id: project-id }
      {
        original-work: original,
        stackoverflow-contribution: stackoverflow,
        ai-assistance: ai,
        prayers-and-luck: prayers,
        timestamp: stacks-block-height,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Deactivate an authorship record
(define-public (deactivate-record (project-id uint))
  (let
    (
      (developer tx-sender)
      (existing-record (map-get? authorship-records { developer: developer, project-id: project-id }))
    )
    (asserts! (is-some existing-record) err-not-found)
    
    (map-set authorship-records
      { developer: developer, project-id: project-id }
      (merge (unwrap-panic existing-record) { is-active: false, timestamp: stacks-block-height })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get authorship record for a developer and project
(define-read-only (get-authorship-record (developer principal) (project-id uint))
  (map-get? authorship-records { developer: developer, project-id: project-id })
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

;; Get project information
(define-read-only (get-project-info (project-id uint))
  (map-get? project-registry { project-id: project-id })
)

;; Calculate dependency score for a developer (higher = more dependent on external sources)
(define-read-only (calculate-dependency-score (developer principal))
  (let
    (
      (stats (map-get? developer-stats { developer: developer }))
    )
    (match stats
      developer-data
        (ok (- u100 (get average-original developer-data)))
      err-not-found
    )
  )
)

;; Check if developer is registered
(define-read-only (is-developer-registered (developer principal))
  (is-some (map-get? developer-registry { developer: developer }))
)

;; Get total projects count
(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

;; Get total developers count
(define-read-only (get-total-developers)
  (ok (var-get total-developers))
)

;; Get the reality check: how much is really your code?
(define-read-only (get-reality-check (developer principal) (project-id uint))
  (let
    (
      (record (map-get? authorship-records { developer: developer, project-id: project-id }))
    )
    (match record
      authorship-data
        (ok {
          your-claim: (get original-work authorship-data),
          reality: "Probably less than you think",
          honesty-score: (if (< (get original-work authorship-data) u50) "Refreshingly honest" "Optimistic")
        })
      err-not-found
    )
  )
)

