;; Peer Review System Contract
;; Coordinates peer review processes and quality assurance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-ALREADY-EXISTS (err u203))
(define-constant ERR-INVALID-STATUS (err u204))

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var next-review-id uint u1)
(define-data-var next-content-id uint u1)

;; Data Maps
(define-map content-submissions
  { content-id: uint }
  {
    creator: principal,
    title: (string-ascii 200),
    content-hash: (string-ascii 64),
    subject-area: (string-ascii 50),
    difficulty-level: uint,
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint
  }
)

(define-map peer-reviews
  { review-id: uint }
  {
    content-id: uint,
    reviewer: principal,
    quality-score: uint,
    accuracy-score: uint,
    clarity-score: uint,
    comments: (string-ascii 500),
    status: (string-ascii 20),
    submitted-at: uint
  }
)

(define-map reviewer-qualifications
  { reviewer: principal, subject-area: (string-ascii 50) }
  {
    qualified: bool,
    qualification-level: uint,
    verified-by: principal,
    verification-date: uint
  }
)

(define-map content-review-assignments
  { content-id: uint, reviewer: principal }
  {
    assigned: bool,
    assigned-at: uint,
    due-date: uint
  }
)

;; Read-only functions
(define-read-only (get-content-submission (content-id uint))
  (map-get? content-submissions { content-id: content-id })
)

(define-read-only (get-peer-review (review-id uint))
  (map-get? peer-reviews { review-id: review-id })
)

(define-read-only (is-reviewer-qualified (reviewer principal) (subject-area (string-ascii 50)))
  (match (map-get? reviewer-qualifications { reviewer: reviewer, subject-area: subject-area })
    qualification-data (get qualified qualification-data)
    false
  )
)

(define-read-only (get-review-assignment (content-id uint) (reviewer principal))
  (map-get? content-review-assignments { content-id: content-id, reviewer: reviewer })
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Public functions
(define-public (submit-content (title (string-ascii 200)) (content-hash (string-ascii 64)) (subject-area (string-ascii 50)) (difficulty-level uint))
  (let
    (
      (content-id (var-get next-content-id))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len content-hash) u0) ERR-INVALID-INPUT)
    (asserts! (> (len subject-area) u0) ERR-INVALID-INPUT)
    (asserts! (<= difficulty-level u5) ERR-INVALID-INPUT)

    (map-set content-submissions
      { content-id: content-id }
      {
        creator: tx-sender,
        title: title,
        content-hash: content-hash,
        subject-area: subject-area,
        difficulty-level: difficulty-level,
        status: "pending-review",
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set next-content-id (+ content-id u1))
    (ok content-id)
  )
)

(define-public (assign-reviewer (content-id uint) (reviewer principal))
  (let
    (
      (content-data (unwrap! (get-content-submission content-id) ERR-NOT-FOUND))
      (subject-area (get subject-area content-data))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-reviewer-qualified reviewer subject-area) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get-review-assignment content-id reviewer)) ERR-ALREADY-EXISTS)

    (map-set content-review-assignments
      { content-id: content-id, reviewer: reviewer }
      {
        assigned: true,
        assigned-at: block-height,
        due-date: (+ block-height u1440) ;; 1440 blocks ~ 1 week
      }
    )

    (ok true)
  )
)

(define-public (submit-review (content-id uint) (quality-score uint) (accuracy-score uint) (clarity-score uint) (comments (string-ascii 500)))
  (let
    (
      (review-id (var-get next-review-id))
      (assignment (unwrap! (get-review-assignment content-id tx-sender) ERR-NOT-AUTHORIZED))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (get assigned assignment) ERR-NOT-AUTHORIZED)
    (asserts! (<= quality-score u10) ERR-INVALID-INPUT)
    (asserts! (<= accuracy-score u10) ERR-INVALID-INPUT)
    (asserts! (<= clarity-score u10) ERR-INVALID-INPUT)

    (map-set peer-reviews
      { review-id: review-id }
      {
        content-id: content-id,
        reviewer: tx-sender,
        quality-score: quality-score,
        accuracy-score: accuracy-score,
        clarity-score: clarity-score,
        comments: comments,
        status: "submitted",
        submitted-at: block-height
      }
    )

    (var-set next-review-id (+ review-id u1))
    (ok review-id)
  )
)

(define-public (qualify-reviewer (reviewer principal) (subject-area (string-ascii 50)) (qualification-level uint))
  (begin
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len subject-area) u0) ERR-INVALID-INPUT)
    (asserts! (<= qualification-level u5) ERR-INVALID-INPUT)

    (map-set reviewer-qualifications
      { reviewer: reviewer, subject-area: subject-area }
      {
        qualified: true,
        qualification-level: qualification-level,
        verified-by: tx-sender,
        verification-date: block-height
      }
    )

    (ok true)
  )
)

(define-public (update-content-status (content-id uint) (new-status (string-ascii 20)))
  (let
    (
      (content-data (unwrap! (get-content-submission content-id) ERR-NOT-FOUND))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq new-status "pending-review")
                  (or (is-eq new-status "under-review")
                      (or (is-eq new-status "approved")
                          (is-eq new-status "rejected")))) ERR-INVALID-INPUT)

    (map-set content-submissions
      { content-id: content-id }
      (merge content-data { status: new-status, updated-at: block-height })
    )

    (ok true)
  )
)

;; Admin functions
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)
