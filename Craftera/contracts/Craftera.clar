;; Craftera Smart Contract
;; A skill-based crafting token system for artisan guilds on Stacks blockchain

;; Constants
(define-constant GUILD-MASTER tx-sender)
(define-constant ERR-MASTER-PERMISSION-REQUIRED (err u300))
(define-constant ERR-INSUFFICIENT-SKILL-LEVEL (err u301))
(define-constant ERR-MATERIALS-ALREADY-FORGED (err u302))
(define-constant ERR-INVALID-CRAFTING-LEVEL (err u303))
(define-constant ERR-ARTISAN-NOT-ENROLLED (err u304))
(define-constant ERR-MASTERY-REQUIREMENT-UNMET (err u305))

;; Token trait implementation
(define-fungible-token craft-materials)

;; Data Variables
(define-data-var total-materials-forged uint u0)
(define-data-var minimum-mastery-level uint u50)
(define-data-var base-material-yield uint u100)

;; Data Maps
(define-map artisan-skill-levels principal uint)
(define-map crafting-achievements principal uint)
(define-map guild-instructors principal bool)
(define-map craftsman-portfolio principal 
  {
    skill-mastery: uint,
    total-creations: uint,
    masterpiece-count: uint,
    last-evaluation: uint
  }
)

;; Private Functions
(define-private (is-guild-master)
  (is-eq tx-sender GUILD-MASTER)
)

(define-private (is-guild-instructor (artisan principal))
  (default-to false (map-get? guild-instructors artisan))
)

(define-private (calculate-material-yield (skill-level uint))
  (let ((base-yield (var-get base-material-yield)))
    (if (>= skill-level u90)
      (* base-yield u3)
      (if (>= skill-level u70)
        (* base-yield u2)
        base-yield
      )
    )
  )
)

;; Public Functions

;; Enroll new artisan in guild
(define-public (enroll-artisan (craftsman principal) (starting-skill uint))
  (begin
    (asserts! (is-guild-master) ERR-MASTER-PERMISSION-REQUIRED)
    (asserts! (<= starting-skill u100) ERR-INVALID-CRAFTING-LEVEL)
    (map-set artisan-skill-levels craftsman starting-skill)
    (map-set craftsman-portfolio craftsman 
      {
        skill-mastery: starting-skill,
        total-creations: u0,
        masterpiece-count: u0,
        last-evaluation: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Appoint guild instructor
(define-public (appoint-instructor (instructor principal))
  (begin
    (asserts! (is-guild-master) ERR-MASTER-PERMISSION-REQUIRED)
    (map-set guild-instructors instructor true)
    (ok true)
  )
)

;; Remove instructor status
(define-public (dismiss-instructor (instructor principal))
  (begin
    (asserts! (is-guild-master) ERR-MASTER-PERMISSION-REQUIRED)
    (map-delete guild-instructors instructor)
    (ok true)
  )
)

;; Evaluate artisan skill (instructors only)
(define-public (evaluate-craftsmanship (artisan principal) (new-skill-level uint) (is-masterpiece bool))
  (let (
    (current-portfolio (unwrap! (map-get? craftsman-portfolio artisan) ERR-ARTISAN-NOT-ENROLLED))
    (total-works (get total-creations current-portfolio))
    (masterpieces (get masterpiece-count current-portfolio))
  )
    (asserts! (is-guild-instructor tx-sender) ERR-MASTER-PERMISSION-REQUIRED)
    (asserts! (<= new-skill-level u100) ERR-INVALID-CRAFTING-LEVEL)
    
    (map-set artisan-skill-levels artisan new-skill-level)
    (map-set craftsman-portfolio artisan 
      {
        skill-mastery: new-skill-level,
        total-creations: (+ total-works u1),
        masterpiece-count: (if is-masterpiece (+ masterpieces u1) masterpieces),
        last-evaluation: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Forge crafting materials based on skill
(define-public (forge-materials)
  (let (
    (artisan-skill (unwrap! (map-get? artisan-skill-levels tx-sender) ERR-ARTISAN-NOT-ENROLLED))
    (material-amount (calculate-material-yield artisan-skill))
    (previously-forged (default-to u0 (map-get? crafting-achievements tx-sender)))
  )
    (asserts! (>= artisan-skill (var-get minimum-mastery-level)) ERR-MASTERY-REQUIREMENT-UNMET)
    (asserts! (is-eq previously-forged u0) ERR-MATERIALS-ALREADY-FORGED)
    
    (try! (ft-mint? craft-materials material-amount tx-sender))
    (map-set crafting-achievements tx-sender material-amount)
    (var-set total-materials-forged (+ (var-get total-materials-forged) material-amount))
    (ok material-amount)
  )
)

;; Trade crafting materials
(define-public (trade-materials (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-MASTER-PERMISSION-REQUIRED)
    (ft-transfer? craft-materials amount sender recipient)
  )
)

;; Consume materials for final creation
(define-public (consume-materials (amount uint))
  (begin
    (try! (ft-burn? craft-materials amount tx-sender))
    (var-set total-materials-forged (- (var-get total-materials-forged) amount))
    (ok true)
  )
)

;; Set minimum mastery requirement (master only)
(define-public (set-mastery-requirement (new-minimum uint))
  (begin
    (asserts! (is-guild-master) ERR-MASTER-PERMISSION-REQUIRED)
    (asserts! (<= new-minimum u100) ERR-INVALID-CRAFTING-LEVEL)
    (var-set minimum-mastery-level new-minimum)
    (ok true)
  )
)

;; Set base material yield (master only)
(define-public (set-material-yield (new-yield uint))
  (begin
    (asserts! (is-guild-master) ERR-MASTER-PERMISSION-REQUIRED)
    (asserts! (> new-yield u0) ERR-INVALID-CRAFTING-LEVEL)
    (var-set base-material-yield new-yield)
    (ok true)
  )
)

;; Read-only Functions

;; Get artisan skill level
(define-read-only (get-skill-level (artisan principal))
  (map-get? artisan-skill-levels artisan)
)

;; Get craftsman portfolio
(define-read-only (get-craftsman-portfolio (artisan principal))
  (map-get? craftsman-portfolio artisan)
)

;; Get crafting achievements
(define-read-only (get-crafting-achievements (artisan principal))
  (map-get? crafting-achievements artisan)
)

;; Get material balance
(define-read-only (get-material-balance (artisan principal))
  (ft-get-balance craft-materials artisan)
)

;; Get total materials forged
(define-read-only (get-total-materials-forged)
  (var-get total-materials-forged)
)

;; Get mastery requirement
(define-read-only (get-mastery-requirement)
  (var-get minimum-mastery-level)
)

;; Get base material yield
(define-read-only (get-base-yield)
  (var-get base-material-yield)
)

;; Check if user is guild instructor
(define-read-only (is-instructor (artisan principal))
  (is-guild-instructor artisan)
)

;; Get token name
(define-read-only (get-name)
  (ok "GuildForge Materials")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "GFM")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u6)
)

;; Get token URI
(define-read-only (get-token-uri)
  (ok (some "https://guildforge.craft/material-metadata"))
)