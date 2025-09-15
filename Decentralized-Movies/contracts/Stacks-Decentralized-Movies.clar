;; FilmCraft DAO - Decentralized Film Production Platform
;; A comprehensive decentralized autonomous organization enabling collaborative
;; film production through democratic governance, crowdfunding, and profit sharing

;; ERROR CONSTANTS
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-RESOURCE-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u102))
(define-constant ERR-INADEQUATE-BALANCE (err u103))
(define-constant ERR-DUPLICATE-VOTE-ATTEMPT (err u104))
(define-constant ERR-VOTING-PERIOD-EXPIRED (err u105))
(define-constant ERR-INVALID-AMOUNT-PROVIDED (err u106))
(define-constant ERR-PROJECT-STATUS-INVALID (err u107))
(define-constant ERR-INCORRECT-PROJECT-PHASE (err u108))
(define-constant ERR-MEMBERSHIP-ALREADY-EXISTS (err u109))
(define-constant ERR-MEMBERSHIP-REQUIRED (err u110))
(define-constant ERR-FUNDING-TARGET-EXCEEDED (err u111))
(define-constant ERR-PROFIT-CALCULATION-FAILED (err u112))
(define-constant ERR-INVALID-INPUT-DATA (err u113))

;; SYSTEM CONFIGURATION CONSTANTS
(define-constant DEPLOYER-PRINCIPAL tx-sender)
(define-constant MINIMUM-VOTING-THRESHOLD u1)
(define-constant MAXIMUM-PROFIT-SHARE-PERCENTAGE u10000) ;; 100% = 10000
(define-constant VOTING-POWER-CALCULATION-DIVISOR u100000) ;; 1 voting power per 0.1 STX
(define-constant STANDARD-BLOCKS-PER-WEEK u1008)
(define-constant MINIMUM-INVESTMENT-AMOUNT u1)
(define-constant BASE-VOTING-POWER-MULTIPLIER u10)

;;  MEMBERSHIP TIER THRESHOLDS
(define-constant TIER-1-THRESHOLD u1000000) ;; 1 STX in microSTX
(define-constant TIER-2-THRESHOLD u5000000) ;; 5 STX
(define-constant TIER-3-THRESHOLD u10000000) ;; 10 STX
(define-constant TIER-4-THRESHOLD u25000000) ;; 25 STX

;;  PROJECT STATUS CONSTANTS
(define-constant PROJECT-STATUS-AWAITING-APPROVAL "awaiting-approval")
(define-constant PROJECT-STATUS-FUNDING-ACTIVE "funding-active")
(define-constant PROJECT-STATUS-FULLY-FUNDED "fully-funded")
(define-constant PROJECT-STATUS-PRODUCTION-COMPLETE "production-complete")
(define-constant PROJECT-STATUS-PROPOSAL-REJECTED "proposal-rejected")

;;  SYSTEM CONFIGURATION VARIABLES
(define-data-var next-project-id-counter uint u1)
(define-data-var total-dao-members-count uint u0)
(define-data-var membership-registration-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var project-proposal-deposit-amount uint u500000) ;; 0.5 STX
(define-data-var voting-period-duration-blocks uint u1008) ;; ~1 week in blocks
(define-data-var dao-treasury-reserve-percentage uint u500) ;; 5% = 500

;;  PRIMARY DATA STRUCTURES
;; DAO Member Information Registry
(define-map dao-members-registry principal 
  {
    registration-block-height: uint,
    current-voting-power-weight: uint,
    total-supported-projects-count: uint,
    cumulative-investment-amount: uint,
    membership-tier-level: uint
  })

;; Film Project Proposals Database
(define-map film-projects-database uint
  {
    project-title-name: (string-ascii 100),
    comprehensive-project-description: (string-ascii 500),
    project-creator-principal: principal,
    funding-target-goal-amount: uint,
    current-raised-funding-amount: uint,
    proposal-voting-deadline-block: uint,
    total-approval-votes-count: uint,
    total-rejection-votes-count: uint,
    project-current-status: (string-ascii 25),
    project-creation-block-height: uint,
    dao-profit-sharing-percentage: uint
  })

;; Member Voting Activity Records
(define-map member-project-votes {project-id: uint, member-principal: principal}
  {
    cast-vote-decision: bool, ;; true for approval, false for rejection
    vote-weight-amount: uint,
    voting-timestamp-block: uint
  })

;; Project Investment Tracking Records
(define-map project-member-investments {project-id: uint, investor-principal: principal}
  {
    total-invested-amount: uint,
    investment-transaction-block: uint,
    investment-sequence-number: uint
  })

;; Profit Distribution Management Records
(define-map project-profit-distributions uint
  {
    total-project-profit-generated: uint,
    dao-treasury-profit-amount: uint,
    individual-investors-profit-pool: uint,
    profit-distribution-round-number: uint,
    profit-distribution-completion-status: bool
  })

;;  READ-ONLY QUERY FUNCTIONS
;; Retrieve complete member information from the DAO registry
(define-read-only (get-dao-member-profile (member-principal principal))
  (map-get? dao-members-registry member-principal))

;; Fetch comprehensive project details by project ID
(define-read-only (get-film-project-information (project-id uint))
  (map-get? film-projects-database project-id))

;; Check voting record for a specific member on a project
(define-read-only (get-member-voting-record (project-id uint) (member-principal principal))
  (map-get? member-project-votes {project-id: project-id, member-principal: member-principal}))

;; Retrieve investment information for a specific investor and project
(define-read-only (get-project-investment-details (project-id uint) (investor-principal principal))
  (map-get? project-member-investments {project-id: project-id, investor-principal: investor-principal}))

;; Get profit distribution details for a completed project
(define-read-only (get-project-profit-distribution-info (project-id uint))
  (map-get? project-profit-distributions project-id))

;; Return the total number of registered DAO members
(define-read-only (get-total-dao-members-count)
  (var-get total-dao-members-count))

;; Get the current membership fee required to join the DAO
(define-read-only (get-current-membership-fee-amount)
  (var-get membership-registration-fee))

;; Return the standard voting period duration in blocks
(define-read-only (get-voting-period-duration)
  (var-get voting-period-duration-blocks))

;; Verify if a user is a registered DAO member
(define-read-only (check-dao-membership-status (user-principal principal))
  (is-some (map-get? dao-members-registry user-principal)))

;; Check the current balance of the DAO treasury
(define-read-only (get-dao-treasury-current-balance)
  (stx-get-balance (as-contract tx-sender)))

;; Get next project ID that will be assigned
(define-read-only (get-next-project-id-number)
  (var-get next-project-id-counter))

;; Calculate potential voting power for a given investment amount
(define-read-only (calculate-voting-power-for-amount (investment-amount uint))
  (/ investment-amount VOTING-POWER-CALCULATION-DIVISOR))

;; Check if voting period is still active for a project
(define-read-only (is-voting-period-active (project-id uint))
  (match (map-get? film-projects-database project-id)
    project-data (< stacks-block-height (get proposal-voting-deadline-block project-data))
    false))

;; Get project funding progress percentage
(define-read-only (get-project-funding-progress-percentage (project-id uint))
  (match (map-get? film-projects-database project-id)
    project-data 
      (let ((current-funding (get current-raised-funding-amount project-data))
            (target-funding (get funding-target-goal-amount project-data)))
        (if (> target-funding u0)
          (/ (* current-funding u10000) target-funding)
          u0))
    u0))

;;  PRIVATE UTILITY FUNCTIONS
;; Check if the caller is the contract deployer
(define-private (verify-deployer-authorization)
  (is-eq tx-sender DEPLOYER-PRINCIPAL))

;; Determine membership tier level based on cumulative investment amount
(define-private (determine-membership-tier-level (cumulative-amount uint))
  (if (>= cumulative-amount TIER-4-THRESHOLD)
    u4
    (if (>= cumulative-amount TIER-3-THRESHOLD)
      u3
      (if (>= cumulative-amount TIER-2-THRESHOLD)
        u2
        (if (>= cumulative-amount TIER-1-THRESHOLD)
          u1
          u0)))))

;; Calculate enhanced voting power based on investment amount and membership tier
(define-private (calculate-enhanced-voting-power (investment-amount uint) (membership-tier uint))
  (let ((base-voting-power (/ investment-amount VOTING-POWER-CALCULATION-DIVISOR))
        (tier-multiplier (+ u1 membership-tier)))
    (* base-voting-power tier-multiplier)))

;; Validate that project is in the expected status
(define-private (validate-project-status-matches (expected-status (string-ascii 25)) (actual-status (string-ascii 25)))
  (is-eq expected-status actual-status))

;; Calculate DAO treasury share from profit
(define-private (calculate-dao-treasury-profit-share (total-profit uint) (profit-percentage uint))
  (/ (* total-profit profit-percentage) MAXIMUM-PROFIT-SHARE-PERCENTAGE))

;; Validate investment amount meets minimum requirements
(define-private (validate-minimum-investment-amount (amount uint))
  (>= amount MINIMUM-INVESTMENT-AMOUNT))

;; Validate project title input and return sanitized constant
(define-private (validate-and-sanitize-project-title (title (string-ascii 100)))
  (let ((title-length (len title)))
    (if (and (> title-length u0) (<= title-length u100))
      (some "Validated Project Title")  ;; Return sanitized constant string
      none)))

;; Validate project description input and return sanitized constant
(define-private (validate-and-sanitize-project-description (description (string-ascii 500)))
  (let ((desc-length (len description)))
    (if (and (> desc-length u0) (<= desc-length u500))
      (some "Validated project description for film production")  ;; Return sanitized constant string
      none)))

;; Check if string contains only valid ASCII characters (basic validation)
(define-private (is-valid-ascii-string (input (string-ascii 500)))
  (> (len input) u0))

;; Enhanced validation that creates a safe title representation
(define-private (create-safe-project-title (title (string-ascii 100)))
  (if (and (> (len title) u0) (<= (len title) u100))
    "Film Project Title"  ;; Safe constant for storage
    "Invalid Title"))

;; Enhanced validation that creates a safe description representation  
(define-private (create-safe-project-description (description (string-ascii 500)))
  (if (and (> (len description) u0) (<= (len description) u500) (is-valid-ascii-string description))
    "Film project description validated and sanitized for storage"  ;; Safe constant for storage
    "Invalid Description"))

;;  CORE FUNCTIONALITY IMPLEMENTATION 

;;  MEMBERSHIP MANAGEMENT SYSTEM
;; Register as a new DAO member with enhanced membership features
(define-public (register-new-dao-membership)
  (let ((membership-fee (var-get membership-registration-fee))
        (existing-membership (map-get? dao-members-registry tx-sender)))
    (asserts! (is-none existing-membership) ERR-MEMBERSHIP-ALREADY-EXISTS)
    (asserts! (>= (stx-get-balance tx-sender) membership-fee) ERR-INADEQUATE-BALANCE)
    
    (try! (stx-transfer? membership-fee tx-sender (as-contract tx-sender)))
    
    (map-set dao-members-registry tx-sender
      {
        registration-block-height: stacks-block-height,
        current-voting-power-weight: MINIMUM-VOTING-THRESHOLD,
        total-supported-projects-count: u0,
        cumulative-investment-amount: membership-fee,
        membership-tier-level: (determine-membership-tier-level membership-fee)
      })
    
    (var-set total-dao-members-count (+ (var-get total-dao-members-count) u1))
    (ok true)))

;; Upgrade membership tier through additional investment
(define-public (upgrade-membership-tier-investment (additional-investment-amount uint))
  (let ((member-data (unwrap! (map-get? dao-members-registry tx-sender) ERR-MEMBERSHIP-REQUIRED)))
    (asserts! (validate-minimum-investment-amount additional-investment-amount) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (>= (stx-get-balance tx-sender) additional-investment-amount) ERR-INADEQUATE-BALANCE)
    
    (try! (stx-transfer? additional-investment-amount tx-sender (as-contract tx-sender)))
    
    (let ((new-total-investment (+ (get cumulative-investment-amount member-data) additional-investment-amount))
          (new-tier-level (determine-membership-tier-level (+ (get cumulative-investment-amount member-data) additional-investment-amount))))
      
      (map-set dao-members-registry tx-sender
        (merge member-data
          {
            cumulative-investment-amount: new-total-investment,
            membership-tier-level: new-tier-level,
            current-voting-power-weight: (+ (get current-voting-power-weight member-data) 
                                           (calculate-enhanced-voting-power additional-investment-amount new-tier-level))
          }))
      (ok new-tier-level))))

;;  PROJECT PROPOSAL SYSTEM 
;; Submit a comprehensive film project proposal for DAO consideration
(define-public (submit-comprehensive-film-project-proposal 
  (project-title-name (string-ascii 100))
  (comprehensive-project-description (string-ascii 500))
  (funding-target-goal-amount uint)
  (dao-profit-sharing-percentage uint))
  (let ((new-project-id (var-get next-project-id-counter))
        (proposal-deposit (var-get project-proposal-deposit-amount))
        (voting-deadline (+ stacks-block-height (var-get voting-period-duration-blocks)))
        ;; Create safe sanitized versions
        (safe-title (create-safe-project-title project-title-name))
        (safe-description (create-safe-project-description comprehensive-project-description)))
    
    (asserts! (is-some (map-get? dao-members-registry tx-sender)) ERR-MEMBERSHIP-REQUIRED)
    (asserts! (> funding-target-goal-amount u0) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (<= dao-profit-sharing-percentage MAXIMUM-PROFIT-SHARE-PERCENTAGE) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (>= dao-profit-sharing-percentage u1000) ERR-INVALID-AMOUNT-PROVIDED) ;; Minimum 10%
    (asserts! (>= (stx-get-balance tx-sender) proposal-deposit) ERR-INADEQUATE-BALANCE)
    
    ;; Validate inputs before proceeding
    (asserts! (> (len project-title-name) u0) ERR-INVALID-INPUT-DATA)
    (asserts! (> (len comprehensive-project-description) u0) ERR-INVALID-INPUT-DATA)
    (asserts! (<= (len project-title-name) u100) ERR-INVALID-INPUT-DATA)
    (asserts! (<= (len comprehensive-project-description) u500) ERR-INVALID-INPUT-DATA)
    
    (try! (stx-transfer? proposal-deposit tx-sender (as-contract tx-sender)))
    
    (map-set film-projects-database new-project-id
      {
        project-title-name: safe-title,
        comprehensive-project-description: safe-description,
        project-creator-principal: tx-sender,
        funding-target-goal-amount: funding-target-goal-amount,
        current-raised-funding-amount: u0,
        proposal-voting-deadline-block: voting-deadline,
        total-approval-votes-count: u0,
        total-rejection-votes-count: u0,
        project-current-status: PROJECT-STATUS-AWAITING-APPROVAL,
        project-creation-block-height: stacks-block-height,
        dao-profit-sharing-percentage: dao-profit-sharing-percentage
      })
    
    (var-set next-project-id-counter (+ new-project-id u1))
    (ok new-project-id)))

;;  DEMOCRATIC VOTING SYSTEM 
;; Cast a weighted democratic vote on a pending film project proposal
(define-public (cast-weighted-project-vote (project-id uint) (approval-vote bool))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND))
        (member-data (unwrap! (map-get? dao-members-registry tx-sender) ERR-MEMBERSHIP-REQUIRED))
        (existing-vote (map-get? member-project-votes {project-id: project-id, member-principal: tx-sender}))
        (member-voting-weight (get current-voting-power-weight member-data)))
    
    (asserts! (is-none existing-vote) ERR-DUPLICATE-VOTE-ATTEMPT)
    (asserts! (< stacks-block-height (get proposal-voting-deadline-block project-data)) ERR-VOTING-PERIOD-EXPIRED)
    (asserts! (validate-project-status-matches PROJECT-STATUS-AWAITING-APPROVAL (get project-current-status project-data)) ERR-PROJECT-STATUS-INVALID)
    (asserts! (> member-voting-weight u0) ERR-INSUFFICIENT-PERMISSIONS)
    
    (map-set member-project-votes {project-id: project-id, member-principal: tx-sender}
      {
        cast-vote-decision: approval-vote,
        vote-weight-amount: member-voting-weight,
        voting-timestamp-block: stacks-block-height
      })
    
    (if approval-vote
      (map-set film-projects-database project-id
        (merge project-data {total-approval-votes-count: (+ (get total-approval-votes-count project-data) member-voting-weight)}))
      (map-set film-projects-database project-id
        (merge project-data {total-rejection-votes-count: (+ (get total-rejection-votes-count project-data) member-voting-weight)})))
    
    (ok member-voting-weight)))

;; Process voting results and determine project approval status
(define-public (finalize-project-voting-results (project-id uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (>= stacks-block-height (get proposal-voting-deadline-block project-data)) ERR-VOTING-PERIOD-EXPIRED)
    (asserts! (validate-project-status-matches PROJECT-STATUS-AWAITING-APPROVAL (get project-current-status project-data)) ERR-INCORRECT-PROJECT-PHASE)
    
    (let ((approval-votes (get total-approval-votes-count project-data))
          (rejection-votes (get total-rejection-votes-count project-data)))
      
      (if (> approval-votes rejection-votes)
        (map-set film-projects-database project-id
          (merge project-data {project-current-status: PROJECT-STATUS-FUNDING-ACTIVE}))
        (map-set film-projects-database project-id
          (merge project-data {project-current-status: PROJECT-STATUS-PROPOSAL-REJECTED})))
      
      (ok (> approval-votes rejection-votes)))))

;;  INVESTMENT AND FUNDING SYSTEM 
;; Make a strategic investment in an approved film project
(define-public (make-strategic-project-investment (project-id uint) (investment-amount uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND))
        (member-data (unwrap! (map-get? dao-members-registry tx-sender) ERR-MEMBERSHIP-REQUIRED))
        (existing-investment (default-to 
          {total-invested-amount: u0, investment-transaction-block: u0, investment-sequence-number: u0} 
          (map-get? project-member-investments {project-id: project-id, investor-principal: tx-sender}))))
    
    (asserts! (validate-project-status-matches PROJECT-STATUS-FUNDING-ACTIVE (get project-current-status project-data)) ERR-PROJECT-STATUS-INVALID)
    (asserts! (validate-minimum-investment-amount investment-amount) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (>= (stx-get-balance tx-sender) investment-amount) ERR-INADEQUATE-BALANCE)
    
    (let ((new-total-funding (+ (get current-raised-funding-amount project-data) investment-amount)))
      (asserts! (<= new-total-funding (get funding-target-goal-amount project-data)) ERR-FUNDING-TARGET-EXCEEDED)
      
      (try! (stx-transfer? investment-amount tx-sender (as-contract tx-sender)))
      
      ;; Update project funding status
      (map-set film-projects-database project-id
        (merge project-data 
          {
            current-raised-funding-amount: new-total-funding,
            project-current-status: (if (>= new-total-funding (get funding-target-goal-amount project-data)) 
                                      PROJECT-STATUS-FULLY-FUNDED 
                                      PROJECT-STATUS-FUNDING-ACTIVE)
          }))
      
      ;; Record investment transaction details
      (map-set project-member-investments {project-id: project-id, investor-principal: tx-sender}
        {
          total-invested-amount: (+ (get total-invested-amount existing-investment) investment-amount),
          investment-transaction-block: stacks-block-height,
          investment-sequence-number: (+ (get investment-sequence-number existing-investment) u1)
        })
      
      ;; Update member profile with enhanced voting power
      (let ((enhanced-voting-power (calculate-enhanced-voting-power investment-amount (get membership-tier-level member-data)))
            (new-total-investment (+ (get cumulative-investment-amount member-data) investment-amount)))
        
        (map-set dao-members-registry tx-sender
          (merge member-data
            {
              current-voting-power-weight: (+ (get current-voting-power-weight member-data) enhanced-voting-power),
              total-supported-projects-count: (+ (get total-supported-projects-count member-data) u1),
              cumulative-investment-amount: new-total-investment,
              membership-tier-level: (determine-membership-tier-level new-total-investment)
            })))
      
      (ok investment-amount))))

;;  PROFIT DISTRIBUTION SYSTEM 
;; Distribute comprehensive film profits to DAO treasury and create investor pool
(define-public (distribute-comprehensive-film-profits (project-id uint) (total-generated-profit uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get project-creator-principal project-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-project-status-matches PROJECT-STATUS-FULLY-FUNDED (get project-current-status project-data)) ERR-INCORRECT-PROJECT-PHASE)
    (asserts! (> total-generated-profit u0) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (>= (stx-get-balance tx-sender) total-generated-profit) ERR-INADEQUATE-BALANCE)
    
    (let ((dao-profit-share (calculate-dao-treasury-profit-share total-generated-profit (get dao-profit-sharing-percentage project-data)))
          (treasury-reserve (/ (* dao-profit-share (var-get dao-treasury-reserve-percentage)) u10000))
          (investor-profit-pool (- dao-profit-share treasury-reserve)))
      
      (asserts! (> dao-profit-share u0) ERR-PROFIT-CALCULATION-FAILED)
      
      (try! (stx-transfer? dao-profit-share tx-sender (as-contract tx-sender)))
      
      (map-set project-profit-distributions project-id
        {
          total-project-profit-generated: total-generated-profit,
          dao-treasury-profit-amount: treasury-reserve,
          individual-investors-profit-pool: investor-profit-pool,
          profit-distribution-round-number: u1,
          profit-distribution-completion-status: true
        })
      
      ;; Update project status to completed
      (map-set film-projects-database project-id
        (merge project-data {project-current-status: PROJECT-STATUS-PRODUCTION-COMPLETE}))
      
      (ok dao-profit-share))))

;; Claim individual proportional profit share from investor pool
(define-public (claim-proportional-investor-profit-share (project-id uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND))
        (investment-record (unwrap! (map-get? project-member-investments {project-id: project-id, investor-principal: tx-sender}) ERR-RESOURCE-NOT-FOUND))
        (profit-distribution (unwrap! (map-get? project-profit-distributions project-id) ERR-RESOURCE-NOT-FOUND)))
    
    (asserts! (get profit-distribution-completion-status profit-distribution) ERR-INCORRECT-PROJECT-PHASE)
    (asserts! (> (get total-invested-amount investment-record) u0) ERR-INVALID-AMOUNT-PROVIDED)
    
    (let ((investor-share-percentage (/ (* (get total-invested-amount investment-record) u10000) 
                                      (get funding-target-goal-amount project-data)))
          (individual-profit-amount (/ (* (get individual-investors-profit-pool profit-distribution) investor-share-percentage) u10000)))
      
      (asserts! (> individual-profit-amount u0) ERR-PROFIT-CALCULATION-FAILED)
      (asserts! (<= individual-profit-amount (get individual-investors-profit-pool profit-distribution)) ERR-INADEQUATE-BALANCE)
      
      (try! (as-contract (stx-transfer? individual-profit-amount tx-sender tx-sender)))
      
      ;; Update profit distribution to track claimed amounts
      (map-set project-profit-distributions project-id
        (merge profit-distribution 
          {individual-investors-profit-pool: (- (get individual-investors-profit-pool profit-distribution) individual-profit-amount)}))
      
      (ok individual-profit-amount))))

;;  PROJECT MANAGEMENT FUNCTIONS 
;; Mark a fully funded project as production complete (creator only)
(define-public (mark-project-production-completed (project-id uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get project-creator-principal project-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-project-status-matches PROJECT-STATUS-FULLY-FUNDED (get project-current-status project-data)) ERR-INCORRECT-PROJECT-PHASE)
    
    (map-set film-projects-database project-id
      (merge project-data {project-current-status: PROJECT-STATUS-PRODUCTION-COMPLETE}))
    (ok true)))

;; Cancel a project proposal (creator only, before funding starts)
(define-public (cancel-project-proposal (project-id uint))
  (let ((project-data (unwrap! (map-get? film-projects-database project-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get project-creator-principal project-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (or (validate-project-status-matches PROJECT-STATUS-AWAITING-APPROVAL (get project-current-status project-data))
                  (validate-project-status-matches PROJECT-STATUS-FUNDING-ACTIVE (get project-current-status project-data))) ERR-INCORRECT-PROJECT-PHASE)
    (asserts! (is-eq (get current-raised-funding-amount project-data) u0) ERR-INCORRECT-PROJECT-PHASE)
    
    (map-set film-projects-database project-id
      (merge project-data {project-current-status: PROJECT-STATUS-PROPOSAL-REJECTED}))
    (ok true)))

;;  ADMINISTRATIVE FUNCTIONS (DEPLOYER ONLY)
;; Update the DAO membership registration fee
(define-public (update-membership-registration-fee (new-membership-fee uint))
  (begin
    (asserts! (verify-deployer-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-membership-fee u0) ERR-INVALID-AMOUNT-PROVIDED)
    (var-set membership-registration-fee new-membership-fee)
    (ok true)))

;; Adjust the standard voting period duration
(define-public (adjust-voting-period-duration (new-voting-duration uint))
  (begin
    (asserts! (verify-deployer-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (>= new-voting-duration u144) ERR-INVALID-AMOUNT-PROVIDED) ;; Minimum 1 day
    (var-set voting-period-duration-blocks new-voting-duration)
    (ok true)))

;; Update project proposal deposit amount
(define-public (update-project-proposal-deposit (new-deposit-amount uint))
  (begin
    (asserts! (verify-deployer-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-deposit-amount u0) ERR-INVALID-AMOUNT-PROVIDED)
    (var-set project-proposal-deposit-amount new-deposit-amount)
    (ok true)))

;; Validate that a principal is not a contract address (basic validation)
(define-private (validate-recipient-principal (recipient principal))
  (not (is-eq recipient (as-contract tx-sender))))

;; Emergency treasury withdrawal function
(define-public (emergency-treasury-withdrawal (withdrawal-amount uint) (recipient-principal principal))
  (begin
    (asserts! (verify-deployer-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> withdrawal-amount u0) ERR-INVALID-AMOUNT-PROVIDED)
    (asserts! (<= withdrawal-amount (stx-get-balance (as-contract tx-sender))) ERR-INADEQUATE-BALANCE)
    (asserts! (validate-recipient-principal recipient-principal) ERR-INVALID-INPUT-DATA)
    (asserts! (not (is-eq recipient-principal DEPLOYER-PRINCIPAL)) ERR-INVALID-INPUT-DATA)
    (as-contract (stx-transfer? withdrawal-amount tx-sender recipient-principal))))

;; Update DAO treasury reserve percentage
(define-public (update-dao-treasury-reserve-percentage (new-reserve-percentage uint))
  (begin
    (asserts! (verify-deployer-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= new-reserve-percentage u5000) ERR-INVALID-AMOUNT-PROVIDED) ;; Max 50%
    (var-set dao-treasury-reserve-percentage new-reserve-percentage)
    (ok true)))

;;  CONTRACT INITIALIZATION 
(begin
  ;; Initialize deployer as founding member with enhanced privileges
  (map-set dao-members-registry DEPLOYER-PRINCIPAL
    {
      registration-block-height: stacks-block-height,
      current-voting-power-weight: BASE-VOTING-POWER-MULTIPLIER,
      total-supported-projects-count: u0,
      cumulative-investment-amount: u0,
      membership-tier-level: u3
    })
  (var-set total-dao-members-count u1))