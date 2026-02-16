;; title: tab-explosion-problem-avoidance-score
;; version: 1.0.0
;; summary: Tracks browser tab proliferation and panic levels during development
;; description: Counts open browser tabs with documentation for simple task (directly proportional to panic level)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-task-not-complete (err u205))

;; Panic level thresholds
(define-constant calm-threshold u5)
(define-constant concerned-threshold u15)
(define-constant panicking-threshold u30)
(define-constant existential-crisis-threshold u50)

;; Data Variables
(define-data-var total-tasks uint u0)
(define-data-var total-users uint u0)
(define-data-var highest-tab-count uint u0)
(define-data-var total-tabs-opened uint u0)

;; Task tracking structure
(define-map task-records
  { user: principal, task-id: uint }
  {
    task-description: (string-ascii 100),
    initial-tab-count: uint,
    peak-tab-count: uint,
    final-tab-count: uint,
    start-time: uint,
    end-time: uint,
    is-complete: bool,
    difficulty-rating: (string-ascii 20)
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-tasks: uint,
    average-tabs: uint,
    max-tabs-ever: uint,
    total-panic-moments: uint,
    calm-tasks: uint,
    crisis-tasks: uint,
    last-activity: uint
  }
)

;; User registration
(define-map user-registry
  { user: principal }
  { registered: bool, registration-time: uint }
)

;; Tab snapshot tracking for a task
(define-map tab-snapshots
  { user: principal, task-id: uint, snapshot-id: uint }
  {
    tab-count: uint,
    timestamp: uint,
    emotional-state: (string-ascii 30)
  }
)

;; Private Functions

;; Determine panic level based on tab count
(define-private (calculate-panic-level (tab-count uint))
  (if (<= tab-count calm-threshold)
    "Zen Master"
    (if (<= tab-count concerned-threshold)
      "Slightly Confused"
      (if (<= tab-count panicking-threshold)
        "Mild Panic"
        (if (<= tab-count existential-crisis-threshold)
          "Full Panic Mode"
          "Existential Crisis"
        )
      )
    )
  )
)

;; Calculate difficulty based on tab trajectory
(define-private (determine-difficulty (initial uint) (peak uint))
  (let
    (
      (tab-growth (- peak initial))
    )
    (if (<= tab-growth u5)
      "Trivial"
      (if (<= tab-growth u15)
        "Easy"
        (if (<= tab-growth u30)
          "Moderate"
          (if (<= tab-growth u50)
            "Hard"
            "Impossible"
          )
        )
      )
    )
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (tab-count uint) (is-crisis bool))
  (let
    (
      (current-stats (default-to
        { total-tasks: u0, average-tabs: u0, max-tabs-ever: u0, total-panic-moments: u0, calm-tasks: u0, crisis-tasks: u0, last-activity: u0 }
        (map-get? user-stats { user: user })
      ))
      (new-task-count (+ (get total-tasks current-stats) u1))
      (new-total-tabs (+ (* (get average-tabs current-stats) (get total-tasks current-stats)) tab-count))
      (new-average (/ new-total-tabs new-task-count))
      (new-max (if (> tab-count (get max-tabs-ever current-stats)) tab-count (get max-tabs-ever current-stats)))
      (new-panic-count (if (> tab-count panicking-threshold) (+ (get total-panic-moments current-stats) u1) (get total-panic-moments current-stats)))
      (new-calm-count (if (<= tab-count calm-threshold) (+ (get calm-tasks current-stats) u1) (get calm-tasks current-stats)))
      (new-crisis-count (if is-crisis (+ (get crisis-tasks current-stats) u1) (get crisis-tasks current-stats)))
    )
    (map-set user-stats
      { user: user }
      {
        total-tasks: new-task-count,
        average-tabs: new-average,
        max-tabs-ever: new-max,
        total-panic-moments: new-panic-count,
        calm-tasks: new-calm-count,
        crisis-tasks: new-crisis-count,
        last-activity: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Register a new user
(define-public (register-user)
  (let
    (
      (user tx-sender)
    )
    (if (is-some (map-get? user-registry { user: user }))
      err-already-exists
      (begin
        (map-set user-registry
          { user: user }
          { registered: true, registration-time: stacks-block-height }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
      )
    )
  )
)

;; Start a new task
(define-public (start-task (task-id uint) (description (string-ascii 100)) (initial-tabs uint))
  (let
    (
      (user tx-sender)
    )
    (asserts! (is-some (map-get? user-registry { user: user })) err-unauthorized)
    (asserts! (is-none (map-get? task-records { user: user, task-id: task-id })) err-already-exists)
    (asserts! (> initial-tabs u0) err-invalid-input)
    
    (map-set task-records
      { user: user, task-id: task-id }
      {
        task-description: description,
        initial-tab-count: initial-tabs,
        peak-tab-count: initial-tabs,
        final-tab-count: u0,
        start-time: stacks-block-height,
        end-time: u0,
        is-complete: false,
        difficulty-rating: "Unknown"
      }
    )
    
    (var-set total-tasks (+ (var-get total-tasks) u1))
    (var-set total-tabs-opened (+ (var-get total-tabs-opened) initial-tabs))
    (ok true)
  )
)

;; Record a tab count snapshot during task
(define-public (record-tab-snapshot (task-id uint) (snapshot-id uint) (current-tabs uint) (emotional-state (string-ascii 30)))
  (let
    (
      (user tx-sender)
      (task (map-get? task-records { user: user, task-id: task-id }))
    )
    (asserts! (is-some task) err-not-found)
    (asserts! (not (get is-complete (unwrap-panic task))) err-task-not-complete)
    
    ;; Update peak if current is higher
    (let
      (
        (current-peak (get peak-tab-count (unwrap-panic task)))
      )
      (if (> current-tabs current-peak)
        (map-set task-records
          { user: user, task-id: task-id }
          (merge (unwrap-panic task) { peak-tab-count: current-tabs })
        )
        true
      )
    )
    
    ;; Record snapshot
    (map-set tab-snapshots
      { user: user, task-id: task-id, snapshot-id: snapshot-id }
      {
        tab-count: current-tabs,
        timestamp: stacks-block-height,
        emotional-state: emotional-state
      }
    )
    
    ;; Update global highest if needed
    (if (> current-tabs (var-get highest-tab-count))
      (var-set highest-tab-count current-tabs)
      true
    )
    
    (var-set total-tabs-opened (+ (var-get total-tabs-opened) current-tabs))
    (ok true)
  )
)

;; Complete a task
(define-public (complete-task (task-id uint) (final-tabs uint))
  (let
    (
      (user tx-sender)
      (task (map-get? task-records { user: user, task-id: task-id }))
    )
    (asserts! (is-some task) err-not-found)
    (asserts! (not (get is-complete (unwrap-panic task))) err-already-exists)
    
    (let
      (
        (task-data (unwrap-panic task))
        (initial (get initial-tab-count task-data))
        (peak (get peak-tab-count task-data))
        (difficulty (determine-difficulty initial peak))
        (is-crisis (> peak existential-crisis-threshold))
      )
      (map-set task-records
        { user: user, task-id: task-id }
        (merge task-data {
          final-tab-count: final-tabs,
          end-time: stacks-block-height,
          is-complete: true,
          difficulty-rating: difficulty
        })
      )
      
      ;; Update user statistics
      (update-user-stats user peak is-crisis)
      (ok true)
    )
  )
)

;; Read-only Functions

;; Get task record
(define-read-only (get-task-record (user principal) (task-id uint))
  (map-get? task-records { user: user, task-id: task-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get tab snapshot
(define-read-only (get-tab-snapshot (user principal) (task-id uint) (snapshot-id uint))
  (map-get? tab-snapshots { user: user, task-id: task-id, snapshot-id: snapshot-id })
)

;; Calculate current panic level for a task
(define-read-only (get-panic-level (user principal) (task-id uint))
  (let
    (
      (task (map-get? task-records { user: user, task-id: task-id }))
    )
    (match task
      task-data
        (ok {
          panic-level: (calculate-panic-level (get peak-tab-count task-data)),
          tab-count: (get peak-tab-count task-data),
          advice: (if (> (get peak-tab-count task-data) panicking-threshold)
                    "Maybe take a break?"
                    "You're doing fine")
        })
      err-not-found
    )
  )
)

;; Get average tabs for user
(define-read-only (get-average-tabs (user principal))
  (let
    (
      (stats (map-get? user-stats { user: user }))
    )
    (match stats
      user-data
        (ok (get average-tabs user-data))
      err-not-found
    )
  )
)

;; Check if user is registered
(define-read-only (is-user-registered (user principal))
  (is-some (map-get? user-registry { user: user }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-tasks: (var-get total-tasks),
    total-users: (var-get total-users),
    highest-tab-count: (var-get highest-tab-count),
    total-tabs-opened: (var-get total-tabs-opened)
  })
)

;; Get productivity assessment
(define-read-only (get-productivity-assessment (user principal))
  (let
    (
      (stats (map-get? user-stats { user: user }))
    )
    (match stats
      user-data
        (ok {
          efficiency-score: (if (< (get average-tabs user-data) u10) "Efficient" "Chaotic"),
          panic-ratio: (if (> (get total-tasks user-data) u0)
                         (/ (* (get total-panic-moments user-data) u100) (get total-tasks user-data))
                         u0),
          diagnosis: (if (> (get crisis-tasks user-data) (get calm-tasks user-data))
                       "You need a better search strategy"
                       "You're handling it well")
        })
      err-not-found
    )
  )
)

