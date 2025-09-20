
;; title: SustainabilityVote
;; version: 1.0.0
;; summary: A collective decision-making system for environmental responsibility and green practices
;; description: This contract enables stakeholders to propose and vote on sustainability initiatives,
;;              track environmental commitments, and manage green practice implementations.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_VOTING_ENDED (err u103))
(define-constant ERR_INVALID_PROPOSAL (err u104))
(define-constant ERR_INSUFFICIENT_VOTES (err u105))

;; Proposal status constants
(define-constant PROPOSAL_ACTIVE u1)
(define-constant PROPOSAL_PASSED u2)
(define-constant PROPOSAL_REJECTED u3)

;; Minimum votes required for a proposal to pass
(define-constant MIN_VOTES_TO_PASS u10)

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var total-registered-voters uint u0)

;; data maps
;; Store proposal details
(define-map proposals
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    status: uint,
    created-at: uint,
    voting-deadline: uint,
    category: (string-ascii 50)
  }
)

;; Track who voted on which proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, timestamp: uint }
)

;; Register stakeholders who can vote
(define-map registered-voters
  principal
  {
    registered-at: uint,
    total-votes-cast: uint,
    reputation-score: uint
  }
)

;; Track sustainability commitments
(define-map sustainability-commitments
  uint
  {
    commitment-text: (string-ascii 200),
    target-date: uint,
    responsible-party: principal,
    status: (string-ascii 20),
    created-from-proposal: uint
  }
)

(define-data-var commitment-counter uint u0)

;; public functions

;; Register as a voter in the sustainability governance system
(define-public (register-voter)
  (let ((voter tx-sender))
    (match (map-get? registered-voters voter)
      existing-voter ERR_UNAUTHORIZED ;; Already registered
      (begin
        (map-set registered-voters voter {
          registered-at: block-height,
          total-votes-cast: u0,
          reputation-score: u100
        })
        (var-set total-registered-voters (+ (var-get total-registered-voters) u1))
        (ok true)
      )
    )
  )
)

;; Create a new sustainability proposal
(define-public (create-proposal
                 (title (string-ascii 100))
                 (description (string-ascii 500))
                 (voting-duration uint)
                 (category (string-ascii 50)))
  (let ((proposal-id (+ (var-get proposal-counter) u1))
        (proposer tx-sender))

    ;; Check if proposer is registered
    (match (map-get? registered-voters proposer)
      voter-info
      (begin
        ;; Create the proposal
        (map-set proposals proposal-id {
          title: title,
          description: description,
          proposer: proposer,
          votes-for: u0,
          votes-against: u0,
          status: PROPOSAL_ACTIVE,
          created-at: block-height,
          voting-deadline: (+ block-height voting-duration),
          category: category
        })
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
      )
      ERR_UNAUTHORIZED ;; Not registered
    )
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let ((voter tx-sender))
    ;; Check if voter is registered
    (match (map-get? registered-voters voter)
      voter-info
      ;; Check if proposal exists
      (match (map-get? proposals proposal-id)
        proposal
        (begin
          ;; Check if voting is still active
          (asserts! (< block-height (get voting-deadline proposal)) ERR_VOTING_ENDED)
          (asserts! (is-eq (get status proposal) PROPOSAL_ACTIVE) ERR_VOTING_ENDED)

          ;; Check if already voted
          (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: voter })) ERR_ALREADY_VOTED)

          ;; Record the vote
          (map-set votes
            { proposal-id: proposal-id, voter: voter }
            { vote: vote-for, timestamp: block-height }
          )

          ;; Update proposal vote counts
          (if vote-for
            (map-set proposals proposal-id
              (merge proposal { votes-for: (+ (get votes-for proposal) u1) }))
            (map-set proposals proposal-id
              (merge proposal { votes-against: (+ (get votes-against proposal) u1) }))
          )

          ;; Update voter statistics
          (map-set registered-voters voter
            (merge voter-info {
              total-votes-cast: (+ (get total-votes-cast voter-info) u1),
              reputation-score: (+ (get reputation-score voter-info) u5)
            })
          )

          (ok true)
        )
        ERR_PROPOSAL_NOT_FOUND
      )
      ERR_UNAUTHORIZED
    )
  )
)

;; Finalize a proposal (check if it passed and update status)
(define-public (finalize-proposal (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
    (begin
      ;; Check if voting period has ended
      (asserts! (>= block-height (get voting-deadline proposal)) ERR_VOTING_ENDED)
      (asserts! (is-eq (get status proposal) PROPOSAL_ACTIVE) ERR_VOTING_ENDED)

      (let ((total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (votes-for (get votes-for proposal))
            (votes-against (get votes-against proposal)))

        ;; Determine if proposal passed
        (let ((new-status
                (if (and (>= total-votes MIN_VOTES_TO_PASS)
                         (> votes-for votes-against))
                  PROPOSAL_PASSED
                  PROPOSAL_REJECTED)))

          ;; Update proposal status
          (map-set proposals proposal-id
            (merge proposal { status: new-status }))

          (ok new-status)
        )
      )
    )
    ERR_PROPOSAL_NOT_FOUND
  )
)

;; Create a sustainability commitment from a passed proposal
(define-public (create-commitment-from-proposal
                 (proposal-id uint)
                 (commitment-text (string-ascii 200))
                 (target-date uint))
  (match (map-get? proposals proposal-id)
    proposal
    (begin
      ;; Check if proposal passed
      (asserts! (is-eq (get status proposal) PROPOSAL_PASSED) ERR_INVALID_PROPOSAL)

      (let ((commitment-id (+ (var-get commitment-counter) u1)))
        (map-set sustainability-commitments commitment-id {
          commitment-text: commitment-text,
          target-date: target-date,
          responsible-party: tx-sender,
          status: "active",
          created-from-proposal: proposal-id
        })
        (var-set commitment-counter commitment-id)
        (ok commitment-id)
      )
    )
    ERR_PROPOSAL_NOT_FOUND
  )
)

;; Update commitment status
(define-public (update-commitment-status (commitment-id uint) (new-status (string-ascii 20)))
  (match (map-get? sustainability-commitments commitment-id)
    commitment
    (begin
      ;; Only the responsible party can update
      (asserts! (is-eq tx-sender (get responsible-party commitment)) ERR_UNAUTHORIZED)

      (map-set sustainability-commitments commitment-id
        (merge commitment { status: new-status }))
      (ok true)
    )
    (err u404) ;; Commitment not found
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get voter information
(define-read-only (get-voter-info (voter principal))
  (map-get? registered-voters voter)
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get commitment details
(define-read-only (get-commitment (commitment-id uint))
  (map-get? sustainability-commitments commitment-id)
)

;; Get total number of proposals
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

;; Get total number of registered voters
(define-read-only (get-voter-count)
  (var-get total-registered-voters)
)

;; Get total number of commitments
(define-read-only (get-commitment-count)
  (var-get commitment-counter)
)

;; Check if a proposal has sufficient votes to pass
(define-read-only (check-proposal-eligibility (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
    (let ((total-votes (+ (get votes-for proposal) (get votes-against proposal))))
      {
        has-min-votes: (>= total-votes MIN_VOTES_TO_PASS),
        votes-for: (get votes-for proposal),
        votes-against: (get votes-against proposal),
        total-votes: total-votes,
        would-pass: (and (>= total-votes MIN_VOTES_TO_PASS)
                         (> (get votes-for proposal) (get votes-against proposal)))
      }
    )
    { has-min-votes: false, votes-for: u0, votes-against: u0, total-votes: u0, would-pass: false }
  )
)

;; private functions

;; Helper function to validate proposal parameters
(define-private (is-valid-proposal-params
                  (title (string-ascii 100))
                  (description (string-ascii 500))
                  (category (string-ascii 50)))
  (and
    (> (len title) u0)
    (> (len description) u0)
    (> (len category) u0)
  )
)

