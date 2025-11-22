;; title: CryptoGov
;; version: 1.0.0
;; summary: Token-weighted governance protocol for DeFi and blockchain networks
;; description: Enables community-driven parameter decisions and protocol evolution voting
;; with token-weighted voting power

;; traits
;;

;; token definitions
;; governance token for voting power
(define-fungible-token gov-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-expired (err u103))
(define-constant err-proposal-not-active (err u104))
(define-constant err-insufficient-tokens (err u105))
(define-constant err-proposal-not-passed (err u106))
(define-constant err-already-executed (err u107))
(define-constant err-invalid-parameter (err u108))
(define-constant err-unauthorized (err u109))

;; proposal status constants
(define-constant status-active u1)
(define-constant status-passed u2)
(define-constant status-rejected u3)
(define-constant status-executed u4)

;; governance parameters
(define-constant proposal-duration u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant min-proposal-tokens u1000000) ;; minimum tokens to create proposal (1 token with 6 decimals)
(define-constant quorum-percentage u20) ;; 20% of total supply must vote
(define-constant pass-threshold u51) ;; 51% of votes must be in favor

;; data vars
;;
(define-data-var proposal-count uint u0)
(define-data-var total-supply uint u0)

;; data maps
;;
;; proposal data structure
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    status: uint,
    executed: bool,
    parameter-key: (string-ascii 50),
    parameter-value: uint
  }
)

;; track who has voted on each proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  {
    vote-amount: uint,
    vote-for: bool
  }
)

;; track token balances
(define-map token-balances
  { owner: principal }
  { balance: uint }
)

;; protocol parameters that can be changed via governance
(define-map protocol-parameters
  { key: (string-ascii 50) }
  { value: uint }
)

;; public functions
;;

;; mint governance tokens (only contract owner can mint initially)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-parameter)
    (try! (ft-mint? gov-token amount recipient))
    (map-set token-balances { owner: recipient }
      { balance: (+ (get-balance recipient) amount) })
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)
  )
)

;; transfer governance tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (>= (get-balance sender) amount) err-insufficient-tokens)
    (try! (ft-transfer? gov-token amount sender recipient))
    (map-set token-balances { owner: sender }
      { balance: (- (get-balance sender) amount) })
    (map-set token-balances { owner: recipient }
      { balance: (+ (get-balance recipient) amount) })
    (ok true)
  )
)

;; create a new governance proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (parameter-key (string-ascii 50))
    (parameter-value uint))
  (let
    (
      (proposer-balance (get-balance tx-sender))
      (new-proposal-id (+ (var-get proposal-count) u1))
      (start-block stacks-block-height)
      (end-block (+ stacks-block-height proposal-duration))
    )
    (asserts! (>= proposer-balance min-proposal-tokens) err-insufficient-tokens)
    (asserts! (> (len title) u0) err-invalid-parameter)

    (map-set proposals
      { proposal-id: new-proposal-id }
      {
        proposer: tx-sender,
        title: title,
        description: description,
        votes-for: u0,
        votes-against: u0,
        start-block: start-block,
        end-block: end-block,
        status: status-active,
        executed: false,
        parameter-key: parameter-key,
        parameter-value: parameter-value
      }
    )

    (var-set proposal-count new-proposal-id)
    (ok new-proposal-id)
  )
)

;; vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (voter-balance (get-balance tx-sender))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (is-none existing-vote) err-already-voted)
    (asserts! (> voter-balance u0) err-insufficient-tokens)
    (asserts! (is-eq (get status proposal) status-active) err-proposal-not-active)
    (asserts! (<= stacks-block-height (get end-block proposal)) err-proposal-expired)

    ;; record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-amount: voter-balance, vote-for: vote-for }
    )

    ;; update proposal vote counts
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        votes-for: (if vote-for
          (+ (get votes-for proposal) voter-balance)
          (get votes-for proposal)),
        votes-against: (if vote-for
          (get votes-against proposal)
          (+ (get votes-against proposal) voter-balance))
      })
    )

    (ok true)
  )
)

;; finalize a proposal after voting period ends
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
      (current-supply (var-get total-supply))
      (quorum-needed (/ (* current-supply quorum-percentage) u100))
      (votes-needed (/ (* total-votes pass-threshold) u100))
    )
    (asserts! (is-eq (get status proposal) status-active) err-proposal-not-active)
    (asserts! (> stacks-block-height (get end-block proposal)) err-proposal-expired)

    ;; check if quorum reached and proposal passed
    (let
      (
        (quorum-reached (>= total-votes quorum-needed))
        (proposal-passed (and quorum-reached (>= (get votes-for proposal) votes-needed)))
        (new-status (if proposal-passed status-passed status-rejected))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: new-status })
      )
      (ok proposal-passed)
    )
  )
)

;; execute a passed proposal
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    (asserts! (is-eq (get status proposal) status-passed) err-proposal-not-passed)
    (asserts! (not (get executed proposal)) err-already-executed)

    ;; update the protocol parameter
    (map-set protocol-parameters
      { key: (get parameter-key proposal) }
      { value: (get parameter-value proposal) }
    )

    ;; mark proposal as executed
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        executed: true,
        status: status-executed
      })
    )

    (ok true)
  )
)

;; set a protocol parameter (governance only, via proposal execution)
(define-public (set-parameter (key (string-ascii 50)) (value uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set protocol-parameters { key: key } { value: value })
    (ok true)
  )
)

;; read only functions
;;

;; get token balance for an address
(define-read-only (get-balance (account principal))
  (default-to u0
    (get balance (map-get? token-balances { owner: account }))
  )
)

;; get total token supply
(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

;; get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; get vote details for a voter on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; get current proposal count
(define-read-only (get-proposal-count)
  (ok (var-get proposal-count))
)

;; get protocol parameter value
(define-read-only (get-parameter (key (string-ascii 50)))
  (map-get? protocol-parameters { key: key })
)

;; check if proposal has reached quorum
(define-read-only (check-quorum (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
          (current-supply (var-get total-supply))
          (quorum-needed (/ (* current-supply quorum-percentage) u100))
        )
        (ok (>= total-votes quorum-needed))
      )
    err-not-found
  )
)

;; check if proposal is currently winning
(define-read-only (is-winning (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
      (let
        (
          (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
          (votes-needed (/ (* total-votes pass-threshold) u100))
        )
        (ok (>= (get votes-for proposal) votes-needed))
      )
    err-not-found
  )
)

;; get voting power of an address
(define-read-only (get-voting-power (account principal))
  (ok (get-balance account))
)

;; private functions
;;

;; initialize default protocol parameters (can be called once by owner)
(define-private (init-parameters)
  (begin
    (map-set protocol-parameters { key: "min-stake" } { value: u1000000 })
    (map-set protocol-parameters { key: "reward-rate" } { value: u5 })
    (map-set protocol-parameters { key: "cooldown-period" } { value: u144 })
    true
  )
)
