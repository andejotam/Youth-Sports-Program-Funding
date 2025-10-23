(define-constant ERR_UNAUTHORIZED (err u1001))
(define-constant ERR_PROGRAM_NOT_FOUND (err u1002))
(define-constant ERR_INSUFFICIENT_FUNDS (err u1003))
(define-constant ERR_INVALID_AMOUNT (err u1004))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u1005))
(define-constant ERR_VOTING_ENDED (err u1006))
(define-constant ERR_ALREADY_VOTED (err u1007))
(define-constant ERR_PROPOSAL_NOT_PASSED (err u1008))
(define-constant ERR_CONTRACT_PAUSED (err u1009))
(define-constant ERR_PROGRAM_EXISTS (err u1010))
(define-constant ERR_INVALID_THRESHOLD (err u1011))
(define-constant ERR_MILESTONE_NOT_FOUND (err u1012))
(define-constant ERR_MILESTONE_ALREADY_COMPLETED (err u1013))
(define-constant ERR_MILESTONE_ALREADY_EXISTS (err u1014))
(define-constant ERR_INVALID_PERCENTAGE (err u1015))

(define-constant CONTRACT_OWNER tx-sender)
(define-constant MIN_DONATION u100000)
(define-constant VOTING_PERIOD u144)
(define-constant MIN_QUORUM u10)
(define-constant APPROVAL_THRESHOLD u60)
(define-constant MAX_MILESTONES u10)

(define-data-var total-funds uint u0)
(define-data-var contract-paused bool false)
(define-data-var proposal-count uint u0)
(define-data-var program-count uint u0)
(define-data-var milestone-count uint u0)

(define-map programs
    { program-id: uint }
    {
        name: (string-ascii 50),
        description: (string-ascii 200),
        organizer: principal,
        total-received: uint,
        active: bool
    }
)

(define-map donations
    { donor: principal, program-id: uint }
    { amount: uint, block-height: uint }
)

(define-map donor-totals
    { donor: principal }
    { total-donated: uint, programs-supported: uint }
)

(define-map proposals
    {
        proposal-id: uint
    }
    {
        program-id: uint,
        amount: uint,
        description: (string-ascii 200),
        proposer: principal,
        votes-for: uint,
        votes-against: uint,
        start-block: uint,
        end-block: uint,
        executed: bool,
        total-voters: uint
    }
)

(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool, voting-power: uint }
)

(define-map program-admins
    { program-id: uint, admin: principal }
    { authorized: bool }
)

(define-map milestones
    { milestone-id: uint }
    {
        proposal-id: uint,
        program-id: uint,
        description: (string-ascii 200),
        funding-percentage: uint,
        amount: uint,
        completed: bool,
        verified-by: (optional principal),
        completion-block: uint
    }
)

(define-map proposal-milestones
    { proposal-id: uint }
    {
        milestone-ids: (list 10 uint),
        total-milestones: uint,
        completed-milestones: uint,
        funds-released: uint
    }
)

(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

(define-private (is-program-admin (program-id uint))
    (match (map-get? program-admins { program-id: program-id, admin: tx-sender })
        admin-data (get authorized admin-data)
        false
    )
)

(define-private (calculate-voting-power (donor principal))
    (match (map-get? donor-totals { donor: donor })
        donor-data (+ (get total-donated donor-data) u1000000)
        u1000000
    )
)

(define-read-only (get-program (program-id uint))
    (map-get? programs { program-id: program-id })
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-donation (donor principal) (program-id uint))
    (map-get? donations { donor: donor, program-id: program-id })
)

(define-read-only (get-donor-stats (donor principal))
    (map-get? donor-totals { donor: donor })
)

(define-read-only (get-contract-stats)
    {
        total-funds: (var-get total-funds),
        program-count: (var-get program-count),
        proposal-count: (var-get proposal-count),
        paused: (var-get contract-paused)
    }
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-milestone (milestone-id uint))
    (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-proposal-milestones (proposal-id uint))
    (map-get? proposal-milestones { proposal-id: proposal-id })
)

(define-public (register-program (name (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (program-id (+ (var-get program-count) u1))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (> (len name) u0) ERR_INVALID_AMOUNT)
        (asserts! (is-none (index-of? name " ")) ERR_INVALID_AMOUNT)
        
        (map-set programs
            { program-id: program-id }
            {
                name: name,
                description: description,
                organizer: tx-sender,
                total-received: u0,
                active: true
            }
        )
        
        (map-set program-admins
            { program-id: program-id, admin: tx-sender }
            { authorized: true }
        )
        
        (var-set program-count program-id)
        (ok program-id)
    )
)

(define-public (donate (program-id uint) (amount uint))
    (let
        (
            (current-donation (default-to { amount: u0, block-height: u0 }
                (map-get? donations { donor: tx-sender, program-id: program-id })))
            (current-stats (default-to { total-donated: u0, programs-supported: u0 }
                (map-get? donor-totals { donor: tx-sender })))
            (program-data (unwrap! (map-get? programs { program-id: program-id }) ERR_PROGRAM_NOT_FOUND))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (>= amount MIN_DONATION) ERR_INVALID_AMOUNT)
        (asserts! (get active program-data) ERR_PROGRAM_NOT_FOUND)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (map-set donations
            { donor: tx-sender, program-id: program-id }
            {
                amount: (+ (get amount current-donation) amount),
                block-height: stacks-block-height
            }
        )
        
        (map-set programs
            { program-id: program-id }
            (merge program-data { total-received: (+ (get total-received program-data) amount) })
        )
        
        (map-set donor-totals
            { donor: tx-sender }
            {
                total-donated: (+ (get total-donated current-stats) amount),
                programs-supported: (if (is-eq (get amount current-donation) u0)
                    (+ (get programs-supported current-stats) u1)
                    (get programs-supported current-stats)
                )
            }
        )
        
        (var-set total-funds (+ (var-get total-funds) amount))
        (ok true)
    )
)

(define-public (create-funding-proposal (program-id uint) (amount uint) (description (string-ascii 200)))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (program-data (unwrap! (map-get? programs { program-id: program-id }) ERR_PROGRAM_NOT_FOUND))
            (start-block stacks-block-height)
            (end-block (+ start-block VOTING_PERIOD))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (<= amount (var-get total-funds)) ERR_INSUFFICIENT_FUNDS)
        (asserts! (get active program-data) ERR_PROGRAM_NOT_FOUND)
        (asserts! (or (is-program-admin program-id) (is-contract-owner)) ERR_UNAUTHORIZED)
        
        (map-set proposals
            { proposal-id: proposal-id }
            {
                program-id: program-id,
                amount: amount,
                description: description,
                proposer: tx-sender,
                votes-for: u0,
                votes-against: u0,
                start-block: start-block,
                end-block: end-block,
                executed: false,
                total-voters: u0
            }
        )
        
        (var-set proposal-count proposal-id)
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal (proposal-id uint) (support bool))
    (let
        (
            (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
            (voter-power (calculate-voting-power tx-sender))
            (current-block stacks-block-height)
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (< current-block (get end-block proposal-data)) ERR_VOTING_ENDED)
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR_ALREADY_VOTED)
        
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: support, voting-power: voter-power }
        )
        
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal-data
                {
                    votes-for: (if support
                        (+ (get votes-for proposal-data) voter-power)
                        (get votes-for proposal-data)
                    ),
                    votes-against: (if (not support)
                        (+ (get votes-against proposal-data) voter-power)
                        (get votes-against proposal-data)
                    ),
                    total-voters: (+ (get total-voters proposal-data) u1)
                }
            )
        )
        
        (ok true)
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
            (program-data (unwrap! (map-get? programs { program-id: (get program-id proposal-data) }) ERR_PROGRAM_NOT_FOUND))
            (total-votes (+ (get votes-for proposal-data) (get votes-against proposal-data)))
            (approval-rate (if (> total-votes u0)
                (/ (* (get votes-for proposal-data) u100) total-votes)
                u0))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (not (get executed proposal-data)) ERR_PROPOSAL_NOT_PASSED)
        (asserts! (>= stacks-block-height (get end-block proposal-data)) ERR_VOTING_ENDED)
        (asserts! (>= (get total-voters proposal-data) MIN_QUORUM) ERR_PROPOSAL_NOT_PASSED)
        (asserts! (>= approval-rate APPROVAL_THRESHOLD) ERR_PROPOSAL_NOT_PASSED)
        (asserts! (<= (get amount proposal-data) (var-get total-funds)) ERR_INSUFFICIENT_FUNDS)
        
        (try! (as-contract (stx-transfer? (get amount proposal-data) tx-sender (get organizer program-data))))
        
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal-data { executed: true })
        )
        
        (var-set total-funds (- (var-get total-funds) (get amount proposal-data)))
        (ok true)
    )
)

(define-public (pause-contract)
    (begin
        (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
        (var-set contract-paused true)
        (ok true)
    )
)

(define-public (unpause-contract)
    (begin
        (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
        (var-set contract-paused false)
        (ok true)
    )
)

(define-public (emergency-withdraw (amount uint))
    (begin
        (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
        (asserts! (<= amount (var-get total-funds)) ERR_INSUFFICIENT_FUNDS)
        (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
        (var-set total-funds (- (var-get total-funds) amount))
        (ok true)
    )
)

(define-public (deactivate-program (program-id uint))
    (let
        (
            (program-data (unwrap! (map-get? programs { program-id: program-id }) ERR_PROGRAM_NOT_FOUND))
        )
        (asserts! (or (is-program-admin program-id) (is-contract-owner)) ERR_UNAUTHORIZED)
        (map-set programs
            { program-id: program-id }
            (merge program-data { active: false })
        )
        (ok true)
    )
)

(define-public (create-milestone (proposal-id uint) (description (string-ascii 200)) (funding-percentage uint))
    (let
        (
            (milestone-id (+ (var-get milestone-count) u1))
            (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
            (program-id (get program-id proposal-data))
            (current-milestones (default-to 
                { milestone-ids: (list), total-milestones: u0, completed-milestones: u0, funds-released: u0 }
                (map-get? proposal-milestones { proposal-id: proposal-id })))
            (milestone-amount (/ (* (get amount proposal-data) funding-percentage) u100))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (not (get executed proposal-data)) ERR_PROPOSAL_NOT_PASSED)
        (asserts! (or (is-program-admin program-id) (is-contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (and (> funding-percentage u0) (<= funding-percentage u100)) ERR_INVALID_PERCENTAGE)
        (asserts! (< (get total-milestones current-milestones) MAX_MILESTONES) ERR_INVALID_AMOUNT)
        
        (map-set milestones
            { milestone-id: milestone-id }
            {
                proposal-id: proposal-id,
                program-id: program-id,
                description: description,
                funding-percentage: funding-percentage,
                amount: milestone-amount,
                completed: false,
                verified-by: none,
                completion-block: u0
            }
        )
        
        (map-set proposal-milestones
            { proposal-id: proposal-id }
            {
                milestone-ids: (unwrap! (as-max-len? (append (get milestone-ids current-milestones) milestone-id) u10) ERR_INVALID_AMOUNT),
                total-milestones: (+ (get total-milestones current-milestones) u1),
                completed-milestones: (get completed-milestones current-milestones),
                funds-released: (get funds-released current-milestones)
            }
        )
        
        (var-set milestone-count milestone-id)
        (ok milestone-id)
    )
)

(define-public (complete-milestone (milestone-id uint))
    (let
        (
            (milestone-data (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR_MILESTONE_NOT_FOUND))
            (proposal-id (get proposal-id milestone-data))
            (program-id (get program-id milestone-data))
            (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
            (program-data (unwrap! (map-get? programs { program-id: program-id }) ERR_PROGRAM_NOT_FOUND))
            (milestone-tracking (unwrap! (map-get? proposal-milestones { proposal-id: proposal-id }) ERR_MILESTONE_NOT_FOUND))
            (milestone-amount (get amount milestone-data))
        )
        (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
        (asserts! (not (get completed milestone-data)) ERR_MILESTONE_ALREADY_COMPLETED)
        (asserts! (get executed proposal-data) ERR_PROPOSAL_NOT_PASSED)
        (asserts! (or (is-program-admin program-id) (is-contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (<= milestone-amount (var-get total-funds)) ERR_INSUFFICIENT_FUNDS)
        
        (try! (as-contract (stx-transfer? milestone-amount tx-sender (get organizer program-data))))
        
        (map-set milestones
            { milestone-id: milestone-id }
            (merge milestone-data 
                {
                    completed: true,
                    verified-by: (some tx-sender),
                    completion-block: stacks-block-height
                }
            )
        )
        
        (map-set proposal-milestones
            { proposal-id: proposal-id }
            (merge milestone-tracking
                {
                    completed-milestones: (+ (get completed-milestones milestone-tracking) u1),
                    funds-released: (+ (get funds-released milestone-tracking) milestone-amount)
                }
            )
        )
        
        (var-set total-funds (- (var-get total-funds) milestone-amount))
        (ok true)
    )
)
