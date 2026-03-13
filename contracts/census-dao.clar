;; PopDAO - Blockchain Census DAO for Real-time Demographic Governance
;; A decentralized autonomous organization for managing population demographics and governance

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMETER (err u103))
(define-constant ERR_VOTING_CLOSED (err u104))
(define-constant ERR_ALREADY_VOTED (err u105))
(define-constant ERR_INSUFFICIENT_BALANCE (err u106))
(define-constant ERR_PROPOSAL_ACTIVE (err u107))
(define-constant ERR_INVALID_AGE (err u108))
(define-constant ERR_INVALID_LOCATION (err u109))

;; Data Variables
(define-data-var total-population uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var registration-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var voting-duration uint u1440) ;; blocks (approximately 10 days)
(define-data-var min-age uint u18)
(define-data-var max-age uint u120)

;; Data Maps
(define-map citizens
  principal
  {
    age: uint,
    location: (string-ascii 50),
    occupation: (string-ascii 50),
    registration-height: uint,
    is-active: bool,
    voting-power: uint
  }
)

(define-map demographic-stats
  (string-ascii 20) ;; category: "age-group", "location", "occupation"
  (list 100 {key: (string-ascii 50), count: uint})
)

(define-map governance-proposals
  uint ;; proposal-id
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    start-height: uint,
    end-height: uint,
    executed: bool,
    proposal-type: (string-ascii 20) ;; "demographic", "governance", "treasury"
  }
)

(define-map proposal-votes
  {proposal-id: uint, voter: principal}
  {vote: bool, weight: uint}
)

(define-map age-groups
  (string-ascii 20)
  uint
)

(define-map location-stats
  (string-ascii 50)
  uint
)

(define-map occupation-stats
  (string-ascii 50)
  uint
)

;; Treasury management
(define-data-var treasury-balance uint u0)

;; Public Functions

;; Citizen Registration
(define-public (register-citizen (age uint) (location (string-ascii 50)) (occupation (string-ascii 50)))
  (let (
    (sender tx-sender)
    (current-height stacks-block-height)
  )
    ;; Validation checks
    (asserts! (and (>= age (var-get min-age)) (<= age (var-get max-age))) ERR_INVALID_AGE)
    (asserts! (> (len location) u0) ERR_INVALID_LOCATION)
    (asserts! (is-none (map-get? citizens sender)) ERR_ALREADY_EXISTS)
    
    ;; Transfer registration fee
    (try! (stx-transfer? (var-get registration-fee) sender (as-contract tx-sender)))
    
    ;; Register citizen
    (map-set citizens sender {
      age: age,
      location: location,
      occupation: occupation,
      registration-height: current-height,
      is-active: true,
      voting-power: (calculate-voting-power age)
    })
    
    ;; Update statistics
    (var-set total-population (+ (var-get total-population) u1))
    (var-set treasury-balance (+ (var-get treasury-balance) (var-get registration-fee)))
    
    ;; Update demographic stats
    (update-age-group-stats age)
    (update-location-stats location)
    (update-occupation-stats occupation)
    
    (ok true)
  )
)

;; Update citizen information
(define-public (update-citizen-info (age uint) (location (string-ascii 50)) (occupation (string-ascii 50)))
  (let (
    (sender tx-sender)
    (citizen-data (unwrap! (map-get? citizens sender) ERR_NOT_FOUND))
  )
    ;; Validation checks
    (asserts! (and (>= age (var-get min-age)) (<= age (var-get max-age))) ERR_INVALID_AGE)
    (asserts! (> (len location) u0) ERR_INVALID_LOCATION)
    (asserts! (get is-active citizen-data) ERR_UNAUTHORIZED)
    
    ;; Update old stats (decrease)
    (decrease-age-group-stats (get age citizen-data))
    (decrease-location-stats (get location citizen-data))
    (decrease-occupation-stats (get occupation citizen-data))
    
    ;; Update citizen record
    (map-set citizens sender (merge citizen-data {
      age: age,
      location: location,
      occupation: occupation,
      voting-power: (calculate-voting-power age)
    }))
    
    ;; Update new stats (increase)
    (update-age-group-stats age)
    (update-location-stats location)
    (update-occupation-stats occupation)
    
    (ok true)
  )
)

;; Deactivate citizenship
(define-public (deactivate-citizenship)
  (let (
    (sender tx-sender)
    (citizen-data (unwrap! (map-get? citizens sender) ERR_NOT_FOUND))
  )
    (asserts! (get is-active citizen-data) ERR_UNAUTHORIZED)
    
    ;; Update citizen status
    (map-set citizens sender (merge citizen-data {is-active: false}))
    
    ;; Update statistics
    (var-set total-population (- (var-get total-population) u1))
    (decrease-age-group-stats (get age citizen-data))
    (decrease-location-stats (get location citizen-data))
    (decrease-occupation-stats (get occupation citizen-data))
    
    (ok true)
  )
)

;; Create governance proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (proposal-type (string-ascii 20)))
  (let (
    (sender tx-sender)
    (proposal-id (+ (var-get proposal-counter) u1))
    (citizen-data (unwrap! (map-get? citizens sender) ERR_NOT_FOUND))
    (current-height stacks-block-height)
  )
    ;; Verify citizen is registered and active
    (asserts! (get is-active citizen-data) ERR_UNAUTHORIZED)
    
    ;; Create proposal
    (map-set governance-proposals proposal-id {
      title: title,
      description: description,
      proposer: sender,
      votes-for: u0,
      votes-against: u0,
      start-height: current-height,
      end-height: (+ current-height (var-get voting-duration)),
      executed: false,
      proposal-type: proposal-type
    })
    
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let (
    (sender tx-sender)
    (citizen-data (unwrap! (map-get? citizens sender) ERR_NOT_FOUND))
    (proposal (unwrap! (map-get? governance-proposals proposal-id) ERR_NOT_FOUND))
    (current-height stacks-block-height)
    (voting-power (get voting-power citizen-data))
  )
    ;; Verification checks
    (asserts! (get is-active citizen-data) ERR_UNAUTHORIZED)
    (asserts! (<= current-height (get end-height proposal)) ERR_VOTING_CLOSED)
    (asserts! (is-none (map-get? proposal-votes {proposal-id: proposal-id, voter: sender})) ERR_ALREADY_VOTED)
    
    ;; Record vote
    (map-set proposal-votes {proposal-id: proposal-id, voter: sender} {
      vote: vote-for,
      weight: voting-power
    })
    
    ;; Update proposal vote counts
    (if vote-for
      (map-set governance-proposals proposal-id 
        (merge proposal {votes-for: (+ (get votes-for proposal) voting-power)}))
      (map-set governance-proposals proposal-id
        (merge proposal {votes-against: (+ (get votes-against proposal) voting-power)}))
    )
    
    (ok true)
  )
)

;; Execute proposal (simplified - would contain actual execution logic)
(define-public (execute-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? governance-proposals proposal-id) ERR_NOT_FOUND))
    (current-height stacks-block-height)
  )
    ;; Verification checks
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get proposer proposal))) ERR_UNAUTHORIZED)
    (asserts! (> current-height (get end-height proposal)) ERR_PROPOSAL_ACTIVE)
    (asserts! (not (get executed proposal)) ERR_ALREADY_EXISTS)
    (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR_UNAUTHORIZED)
    
    ;; Mark as executed
    (map-set governance-proposals proposal-id (merge proposal {executed: true}))
    
    (ok true)
  )
)

;; Read-only Functions

;; Get citizen information
(define-read-only (get-citizen-info (citizen principal))
  (map-get? citizens citizen)
)

;; Get demographic statistics
(define-read-only (get-total-population)
  (var-get total-population)
)

;; Get age group statistics
(define-read-only (get-age-group-count (age-group (string-ascii 20)))
  (default-to u0 (map-get? age-groups age-group))
)

;; Get location statistics
(define-read-only (get-location-count (location (string-ascii 50)))
  (default-to u0 (map-get? location-stats location))
)

;; Get occupation statistics
(define-read-only (get-occupation-count (occupation (string-ascii 50)))
  (default-to u0 (map-get? occupation-stats occupation))
)

;; Get proposal information
(define-read-only (get-proposal (proposal-id uint))
  (map-get? governance-proposals proposal-id)
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? proposal-votes {proposal-id: proposal-id, voter: voter})
)

;; Get treasury balance
(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

;; Get voting power for age
(define-read-only (calculate-voting-power (age uint))
  (if (<= age u25)
    u1  ;; Young adults: 1x voting power
    (if (<= age u65)
      u2  ;; Working age: 2x voting power
      u1  ;; Seniors: 1x voting power
    )
  )
)

;; Private Functions

;; Age group categorization and stats
(define-private (get-age-group (age uint))
  (if (<= age u25)
    "young-adult"
    (if (<= age u40)
      "adult"
      (if (<= age u65)
        "middle-age"
        "senior"
      )
    )
  )
)

(define-private (update-age-group-stats (age uint))
  (let ((age-group (get-age-group age)))
    (map-set age-groups age-group 
      (+ (default-to u0 (map-get? age-groups age-group)) u1))
  )
)

(define-private (decrease-age-group-stats (age uint))
  (let ((age-group (get-age-group age)))
    (map-set age-groups age-group 
      (- (default-to u0 (map-get? age-groups age-group)) u1))
  )
)

;; Location stats management
(define-private (update-location-stats (location (string-ascii 50)))
  (map-set location-stats location
    (+ (default-to u0 (map-get? location-stats location)) u1))
)

(define-private (decrease-location-stats (location (string-ascii 50)))
  (map-set location-stats location
    (- (default-to u0 (map-get? location-stats location)) u1))
)

;; Occupation stats management
(define-private (update-occupation-stats (occupation (string-ascii 50)))
  (map-set occupation-stats occupation
    (+ (default-to u0 (map-get? occupation-stats occupation)) u1))
)

(define-private (decrease-occupation-stats (occupation (string-ascii 50)))
  (map-set occupation-stats occupation
    (- (default-to u0 (map-get? occupation-stats occupation)) u1))
)

;; Admin Functions (only contract owner)

;; Update registration fee
(define-public (set-registration-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set registration-fee new-fee)
    (ok true)
  )
)

;; Update voting duration
(define-public (set-voting-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set voting-duration new-duration)
    (ok true)
  )
)

;; Withdraw from treasury (governance controlled)
(define-public (withdraw-treasury (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= amount (var-get treasury-balance)) ERR_INSUFFICIENT_BALANCE)
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (var-set treasury-balance (- (var-get treasury-balance) amount))
    (ok true)
  )
)

;; title: census-dao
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

