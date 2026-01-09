

(define-non-fungible-token character-nft uint)
(define-non-fungible-token equipment-nft uint)

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-LISTING-NOT-FOUND (err u102))
(define-constant ERR-WRONG-COMMISSION (err u103))
(define-constant ERR-PRICE-ZERO (err u104))
(define-constant ERR-INSUFFICIENT-FUNDS (err u105))
(define-constant ERR-NFT-NOT-FOUND (err u106))
(define-constant ERR-INVALID-CHARACTER-CLASS (err u107))
(define-constant ERR-MINT-LIMIT-EXCEEDED (err u108))
(define-constant ERR-CHARACTER-ALREADY-STAKED (err u109))
(define-constant ERR-CHARACTER-NOT-STAKED (err u110))
(define-constant ERR-STAKING-REWARD-POOL-EMPTY (err u111))
(define-constant ERR-SAME-CHARACTER-FUSION (err u112))
(define-constant ERR-CHARACTER-ON-COOLDOWN (err u113))
(define-constant ERR-FUSION-DISABLED (err u114))
(define-constant ERR-CHARACTER-ON-QUEST (err u115))
(define-constant ERR-INSUFFICIENT-ENERGY (err u116))
(define-constant ERR-QUEST-NOT-FOUND (err u117))
(define-constant ERR-QUEST-DISABLED (err u118))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u119))
(define-constant ERR-SLOT-OCCUPIED (err u120))
(define-constant ERR-WRONG-EQUIPMENT-TYPE (err u121))
(define-constant ERR-ITEM-ALREADY-EQUIPPED (err u122))
(define-constant ERR-NOT-ALLOWED (err u123))

(define-data-var last-token-id uint u0)
(define-data-var mint-price uint u1000000)
(define-data-var commission uint u250)
(define-data-var max-supply uint u10000)
(define-data-var allowlist-enabled bool false)
(define-data-var base-uri (string-ascii 256) "https://api.character-nft.com/metadata/")
(define-data-var staking-reward-pool uint u100000000)
(define-data-var daily-reward-rate uint u1000)
(define-data-var fusion-price uint u2000000)
(define-data-var fusion-cooldown uint u86400)
(define-data-var fusion-enabled bool true)
(define-data-var quest-reward-pool uint u50000000)
(define-data-var quest-enabled bool true)
(define-data-var quest-energy-cost uint u20)
(define-data-var quest-cooldown uint u3600)
(define-data-var last-equipment-id uint u0)
(define-data-var equipment-mint-price uint u500000)

(define-map character-data
  uint
  {
    name: (string-ascii 50),
    class: (string-ascii 20),
    strength: uint,
    agility: uint,
    intelligence: uint,
    luck: uint,
    level: uint,
    experience: uint,
    creator: principal,
    energy: uint
  }
)

(define-map character-listings
  uint
  {
    price: uint,
    seller: principal
  }
)

(define-map user-mint-count principal uint)

(define-map allowed-minters
  principal
  bool
)

(define-map character-staking
  uint
  {
    staker: principal,
    stake-time: uint,
    last-claim: uint
  }
)

(define-map fusion-cooldowns
  uint
  uint
)

(define-map character-quests
  uint
  {
    quest-type: (string-ascii 20),
    start-time: uint,
    end-time: uint
  }
)

(define-map quest-templates
  (string-ascii 20)
  {
    difficulty: uint,
    duration: uint,
    required-stat: uint,
    stat-type: (string-ascii 20),
    base-reward: uint,
    exp-reward: uint
  }
)

(define-map equipment-data
  uint
  {
    name: (string-ascii 50),
    equipment-type: (string-ascii 20),
    rarity: (string-ascii 20),
    strength-bonus: uint,
    agility-bonus: uint,
    intelligence-bonus: uint,
    luck-bonus: uint,
    creator: principal
  }
)

(define-map character-equipment
  uint
  {
    weapon: (optional uint),
    armor: (optional uint),
    accessory: (optional uint)
  }
)

(define-map equipment-owner
  uint
  uint
)

(define-data-var default-royalty-recipient principal CONTRACT-OWNER)
(define-data-var default-royalty-bps uint u250)
(define-map token-royalty
  uint
  {
    recipient: principal,
    bps: uint
  }
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? character-nft token-id))
)

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some (concat (var-get base-uri) (int-to-ascii token-id))))
)

(define-read-only (get-character-data (token-id uint))
  (ok (map-get? character-data token-id))
)

(define-read-only (get-character-listing (token-id uint))
  (ok (map-get? character-listings token-id))
)

(define-read-only (get-mint-price)
  (ok (var-get mint-price))
)

(define-read-only (get-commission)
  (ok (var-get commission))
)

(define-read-only (get-max-supply)
  (ok (var-get max-supply))
)

(define-read-only (get-user-mint-count (user principal))
  (default-to u0 (map-get? user-mint-count user))
)

(define-read-only (get-fusion-price)
  (ok (var-get fusion-price))
)

(define-read-only (get-fusion-cooldown)
  (ok (var-get fusion-cooldown))
)

(define-read-only (is-fusion-enabled)
  (ok (var-get fusion-enabled))
)

(define-read-only (get-character-cooldown (token-id uint))
  (ok (map-get? fusion-cooldowns token-id))
)

(define-read-only (get-quest-reward-pool)
  (ok (var-get quest-reward-pool))
)

(define-read-only (is-quest-enabled)
  (ok (var-get quest-enabled))
)

(define-read-only (get-character-quest (token-id uint))
  (ok (map-get? character-quests token-id))
)

(define-read-only (get-quest-template (quest-type (string-ascii 20)))
  (ok (map-get? quest-templates quest-type))
)

(define-read-only (get-equipment-data (equipment-id uint))
  (ok (map-get? equipment-data equipment-id))
)

(define-read-only (get-character-equipment (token-id uint))
  (ok (map-get? character-equipment token-id))
)

(define-read-only (get-equipment-owner-id (equipment-id uint))
  (ok (map-get? equipment-owner equipment-id))
)

(define-read-only (get-last-equipment-id)
  (ok (var-get last-equipment-id))
)

(define-read-only (get-character-staking (token-id uint))
  (ok (map-get? character-staking token-id))
)

(define-read-only (get-staking-reward-pool)
  (ok (var-get staking-reward-pool))
)

(define-read-only (get-default-royalty)
  (ok { recipient: (var-get default-royalty-recipient), bps: (var-get default-royalty-bps) })
)

(define-read-only (get-token-royalty (token-id uint))
  (ok (map-get? token-royalty token-id))
)

(define-read-only (get-royalty-info (token-id uint) (sale-price uint))
  (let
    (
      (override (map-get? token-royalty token-id))
      (recipient (if (is-some override) (get recipient (unwrap-panic override)) (var-get default-royalty-recipient)))
      (bps (if (is-some override) (get bps (unwrap-panic override)) (var-get default-royalty-bps)))
      (amount (/ (* sale-price bps) u10000))
    )
    (ok { recipient: recipient, amount: amount, bps: bps })
  )
)

(define-read-only (calculate-staking-reward (token-id uint))
  (let 
    (
      (staking-info (unwrap! (map-get? character-staking token-id) (err u0)))
      (character (unwrap! (map-get? character-data token-id) (err u0)))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
      (last-claim (get last-claim staking-info))
      (time-diff (- current-time last-claim))
      (days-staked (/ time-diff u86400))
      (character-level (get level character))
      (total-stats (+ (+ (get strength character) (get agility character))
                      (+ (get intelligence character) (get luck character))))
      (base-reward (* days-staked (var-get daily-reward-rate)))
      (level-bonus (/ (* base-reward character-level) u10))
      (stats-bonus (/ (* base-reward total-stats) u1000))
      (total-reward (+ base-reward (+ level-bonus stats-bonus)))
    )
    (ok total-reward)
  )
)

(define-private (generate-random-stat (seed uint) (multiplier uint))
  (+ u1 (mod (* seed multiplier) u100))
)

(define-private (get-character-class (class-seed uint))
  (let ((class-type (mod class-seed u4)))
    (if (is-eq class-type u0)
      "Warrior"
      (if (is-eq class-type u1)
        "Mage"
        (if (is-eq class-type u2)
          "Archer"
          "Rogue"
        )
      )
    )
  )
)

(define-private (inherit-stat (parent1-stat uint) (parent2-stat uint) (seed uint))
  (let 
    (
      (average (/ (+ parent1-stat parent2-stat) u2))
      (variance (mod seed u21))
      (adjustment (- variance u10))
    )
    (+ average adjustment)
  )
)

(define-private (inherit-class (parent1-class (string-ascii 20)) (parent2-class (string-ascii 20)) (seed uint))
  (if (is-eq (mod seed u2) u0)
    parent1-class
    parent2-class
  )
)

(define-private (get-character-stat (character {name: (string-ascii 50), class: (string-ascii 20), strength: uint, agility: uint, intelligence: uint, luck: uint, level: uint, experience: uint, creator: principal, energy: uint}) (stat-type (string-ascii 20)))
  (if (is-eq stat-type "strength")
    (get strength character)
    (if (is-eq stat-type "agility")
      (get agility character)
      (if (is-eq stat-type "intelligence")
        (get intelligence character)
        (get luck character)
      )
    )
  )
)

(define-private (calculate-quest-success (character-stat uint) (required-stat uint) (character-class (string-ascii 20)) (quest-type (string-ascii 20)))
  (let
    (
      (class-bonus (if (or (and (is-eq character-class "Warrior") (is-eq quest-type "combat"))
                           (and (is-eq character-class "Mage") (is-eq quest-type "magic"))
                           (and (is-eq character-class "Archer") (is-eq quest-type "exploration"))
                           (and (is-eq character-class "Rogue") (is-eq quest-type "stealth")))
                     u20 u0))
      (total-stat (+ character-stat class-bonus))
    )
    (>= total-stat required-stat)
  )
)

(define-private (generate-character-stats (token-id uint))
  (let 
    (
      (seed (+ token-id (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1)))))
      (strength (generate-random-stat seed u7))
      (agility (generate-random-stat seed u11))
      (intelligence (generate-random-stat seed u13))
      (luck (generate-random-stat seed u17))
      (class-seed (generate-random-stat seed u19))
      (character-class (get-character-class class-seed))
    )
    {
      strength: strength,
      agility: agility,
      intelligence: intelligence,
      luck: luck,
      class: character-class
    }
  )
)

(define-public (mint-character (character-name (string-ascii 50)))
  (let 
    (
      (token-id (+ (var-get last-token-id) u1))
      (current-supply (var-get last-token-id))
      (max-supply-limit (var-get max-supply))
      (current-mint-count (get-user-mint-count tx-sender))
      (mint-cost (var-get mint-price))
    )
    (asserts! (< current-supply max-supply-limit) ERR-MINT-LIMIT-EXCEEDED)
    (asserts! (< current-mint-count u5) ERR-MINT-LIMIT-EXCEEDED)
    (asserts! (or (not (var-get allowlist-enabled)) (is-some (map-get? allowed-minters tx-sender))) ERR-NOT-ALLOWED)
    
    (try! (stx-transfer? mint-cost tx-sender CONTRACT-OWNER))
    (try! (nft-mint? character-nft token-id tx-sender))
    
    (let 
      (
        (stats (generate-character-stats token-id))
      )
      (map-set character-data token-id
        {
          name: character-name,
          class: (get class stats),
          strength: (get strength stats),
          agility: (get agility stats),
          intelligence: (get intelligence stats),
          luck: (get luck stats),
          level: u1,
          experience: u0,
          creator: tx-sender,
          energy: u100
        }
      )
    )
    
    (map-set user-mint-count tx-sender (+ current-mint-count u1))
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-TOKEN-OWNER)
    (map-delete character-listings token-id)
    (nft-transfer? character-nft token-id sender recipient)
  )
)

(define-public (list-character (token-id uint) (price uint))
  (let 
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (> price u0) ERR-PRICE-ZERO)
    
    (map-set character-listings token-id
      {
        price: price,
        seller: tx-sender
      }
    )
    (ok true)
  )
)

(define-public (unlist-character (token-id uint))
  (let 
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (map-delete character-listings token-id)
    (ok true)
  )
)

(define-public (buy-character (token-id uint))
  (let 
    (
      (listing (unwrap! (map-get? character-listings token-id) ERR-LISTING-NOT-FOUND))
      (price (get price listing))
      (seller (get seller listing))
      (commission-amount (/ (* price (var-get commission)) u10000))
      (seller-amount (- price commission-amount))
    )
    (try! (stx-transfer? seller-amount tx-sender seller))
    (try! (stx-transfer? commission-amount tx-sender CONTRACT-OWNER))
    (try! (nft-transfer? character-nft token-id seller tx-sender))
    
    (map-delete character-listings token-id)
    (ok true)
  )
)

(define-public (level-up-character (token-id uint))
  (let 
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (character (unwrap! (map-get? character-data token-id) ERR-NFT-NOT-FOUND))
      (current-level (get level character))
      (current-exp (get experience character))
      (exp-required (* current-level u100))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (>= current-exp exp-required) ERR-INSUFFICIENT-FUNDS)
    
    (map-set character-data token-id
      (merge character
        {
          level: (+ current-level u1),
          experience: (- current-exp exp-required),
          strength: (+ (get strength character) u1),
          agility: (+ (get agility character) u1),
          intelligence: (+ (get intelligence character) u1),
          luck: (+ (get luck character) u1)
        }
      )
    )
    (ok true)
  )
)

(define-public (gain-experience (token-id uint) (exp-amount uint))
  (let 
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (character (unwrap! (map-get? character-data token-id) ERR-NFT-NOT-FOUND))
      (current-exp (get experience character))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    
    (map-set character-data token-id
      (merge character
        {
          experience: (+ current-exp exp-amount)
        }
      )
    )
    (ok true)
  )
)

(define-public (set-mint-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set mint-price new-price)
    (ok true)
  )
)

(define-public (set-commission (new-commission uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (<= new-commission u1000) ERR-WRONG-COMMISSION)
    (var-set commission new-commission)
    (ok true)
  )
)

(define-public (set-allowlist-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set allowlist-enabled enabled)
    (ok true)
  )
)

(define-public (allow-minter (user principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set allowed-minters user true)
    (ok true)
  )
)

(define-public (remove-minter (user principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-delete allowed-minters user)
    (ok true)
  )
)

(define-public (set-base-uri (new-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set base-uri new-uri)
    (ok true)
  )
)

(define-public (stake-character (token-id uint))
  (let 
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-none (map-get? character-staking token-id)) ERR-CHARACTER-ALREADY-STAKED)
    (asserts! (is-none (map-get? character-listings token-id)) ERR-LISTING-NOT-FOUND)
    
    (map-set character-staking token-id
      {
        staker: tx-sender,
        stake-time: current-time,
        last-claim: current-time
      }
    )
    (ok true)
  )
)

(define-public (unstake-character (token-id uint))
  (let 
    (
      (staking-info (unwrap! (map-get? character-staking token-id) ERR-CHARACTER-NOT-STAKED))
      (staker (get staker staking-info))
    )
    (asserts! (is-eq tx-sender staker) ERR-NOT-TOKEN-OWNER)
    
    (try! (claim-staking-reward token-id))
    (map-delete character-staking token-id)
    (ok true)
  )
)

(define-public (claim-staking-reward (token-id uint))
  (let 
    (
      (staking-info (unwrap! (map-get? character-staking token-id) ERR-CHARACTER-NOT-STAKED))
      (staker (get staker staking-info))
      (reward-amount (unwrap-panic (calculate-staking-reward token-id)))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
      (current-pool (var-get staking-reward-pool))
    )
    (asserts! (is-eq tx-sender staker) ERR-NOT-TOKEN-OWNER)
    (asserts! (>= current-pool reward-amount) ERR-STAKING-REWARD-POOL-EMPTY)
    (asserts! (> reward-amount u0) ERR-INSUFFICIENT-FUNDS)
    
    (try! (as-contract (stx-transfer? reward-amount tx-sender staker)))
    (var-set staking-reward-pool (- current-pool reward-amount))
    
    (map-set character-staking token-id
      (merge staking-info
        {
          last-claim: current-time
        }
      )
    )
    (ok reward-amount)
  )
)

(define-public (fund-staking-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set staking-reward-pool (+ (var-get staking-reward-pool) amount))
    (ok true)
  )
)

(define-public (set-daily-reward-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set daily-reward-rate new-rate)
    (ok true)
  )
)

(define-public (fuse-characters (parent1-id uint) (parent2-id uint) (offspring-name (string-ascii 50)))
  (let 
    (
      (parent1-owner (unwrap! (nft-get-owner? character-nft parent1-id) ERR-NFT-NOT-FOUND))
      (parent2-owner (unwrap! (nft-get-owner? character-nft parent2-id) ERR-NFT-NOT-FOUND))
      (parent1-data (unwrap! (map-get? character-data parent1-id) ERR-NFT-NOT-FOUND))
      (parent2-data (unwrap! (map-get? character-data parent2-id) ERR-NFT-NOT-FOUND))
      (fusion-cost (var-get fusion-price))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
      (cooldown-period (var-get fusion-cooldown))
      (parent1-cooldown (default-to u0 (map-get? fusion-cooldowns parent1-id)))
      (parent2-cooldown (default-to u0 (map-get? fusion-cooldowns parent2-id)))
      (new-token-id (+ (var-get last-token-id) u1))
      (fusion-seed (+ (+ parent1-id parent2-id) current-time))
    )
    (asserts! (var-get fusion-enabled) ERR-FUSION-DISABLED)
    (asserts! (is-eq tx-sender parent1-owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-eq tx-sender parent2-owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (is-eq parent1-id parent2-id)) ERR-SAME-CHARACTER-FUSION)
    (asserts! (is-none (map-get? character-staking parent1-id)) ERR-CHARACTER-ALREADY-STAKED)
    (asserts! (is-none (map-get? character-staking parent2-id)) ERR-CHARACTER-ALREADY-STAKED)
    (asserts! (>= current-time parent1-cooldown) ERR-CHARACTER-ON-COOLDOWN)
    (asserts! (>= current-time parent2-cooldown) ERR-CHARACTER-ON-COOLDOWN)
    
    (try! (stx-transfer? fusion-cost tx-sender CONTRACT-OWNER))
    (try! (nft-burn? character-nft parent1-id tx-sender))
    (try! (nft-burn? character-nft parent2-id tx-sender))
    (try! (nft-mint? character-nft new-token-id tx-sender))
    
    (let 
      (
        (inherited-strength (inherit-stat (get strength parent1-data) (get strength parent2-data) (+ fusion-seed u7)))
        (inherited-agility (inherit-stat (get agility parent1-data) (get agility parent2-data) (+ fusion-seed u11)))
        (inherited-intelligence (inherit-stat (get intelligence parent1-data) (get intelligence parent2-data) (+ fusion-seed u13)))
        (inherited-luck (inherit-stat (get luck parent1-data) (get luck parent2-data) (+ fusion-seed u17)))
        (inherited-class (inherit-class (get class parent1-data) (get class parent2-data) (+ fusion-seed u19)))
        (inherited-level (/ (+ (get level parent1-data) (get level parent2-data)) u2))
      )
      (map-set character-data new-token-id
        {
          name: offspring-name,
          class: inherited-class,
          strength: inherited-strength,
          agility: inherited-agility,
          intelligence: inherited-intelligence,
          luck: inherited-luck,
          level: inherited-level,
          experience: u0,
          creator: tx-sender,
          energy: u100
        }
      )
      
      (map-set fusion-cooldowns new-token-id (+ current-time cooldown-period))
      (map-delete character-listings parent1-id)
      (map-delete character-listings parent2-id)
      (map-delete fusion-cooldowns parent1-id)
      (map-delete fusion-cooldowns parent2-id)
      (var-set last-token-id new-token-id)
      (ok new-token-id)
    )
  )
)

(define-public (set-fusion-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set fusion-price new-price)
    (ok true)
  )
)

(define-public (set-fusion-cooldown (new-cooldown uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set fusion-cooldown new-cooldown)
    (ok true)
  )
)

(define-public (toggle-fusion)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set fusion-enabled (not (var-get fusion-enabled)))
    (ok true)
  )
)

(define-public (start-quest (token-id uint) (quest-type (string-ascii 20)))
  (let
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (character (unwrap! (map-get? character-data token-id) ERR-NFT-NOT-FOUND))
      (quest-template (unwrap! (map-get? quest-templates quest-type) ERR-QUEST-NOT-FOUND))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
      (energy-cost (var-get quest-energy-cost))
      (character-energy (get energy character))
      (required-stat (get required-stat quest-template))
      (stat-type (get stat-type quest-template))
      (character-stat (get-character-stat character stat-type))
      (character-class (get class character))
      (quest-duration (get duration quest-template))
    )
    (asserts! (var-get quest-enabled) ERR-QUEST-DISABLED)
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-none (map-get? character-quests token-id)) ERR-CHARACTER-ON-QUEST)
    (asserts! (is-none (map-get? character-staking token-id)) ERR-CHARACTER-ALREADY-STAKED)
    (asserts! (>= character-energy energy-cost) ERR-INSUFFICIENT-ENERGY)
    
    (map-set character-data token-id
      (merge character
        {
          energy: (- character-energy energy-cost)
        }
      )
    )
    
    (map-set character-quests token-id
      {
        quest-type: quest-type,
        start-time: current-time,
        end-time: (+ current-time quest-duration)
      }
    )
    (ok true)
  )
)

(define-public (complete-quest (token-id uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (character (unwrap! (map-get? character-data token-id) ERR-NFT-NOT-FOUND))
      (quest-info (unwrap! (map-get? character-quests token-id) ERR-CHARACTER-ON-QUEST))
      (quest-type (get quest-type quest-info))
      (quest-template (unwrap! (map-get? quest-templates quest-type) ERR-QUEST-NOT-FOUND))
      (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
      (end-time (get end-time quest-info))
      (required-stat (get required-stat quest-template))
      (stat-type (get stat-type quest-template))
      (character-stat (get-character-stat character stat-type))
      (character-class (get class character))
      (base-reward (get base-reward quest-template))
      (exp-reward (get exp-reward quest-template))
      (quest-pool (var-get quest-reward-pool))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (>= current-time end-time) ERR-CHARACTER-ON-QUEST)
    
    (let
      (
        (quest-success (calculate-quest-success character-stat required-stat character-class quest-type))
        (reward-amount (if quest-success base-reward (/ base-reward u2)))
        (exp-amount (if quest-success exp-reward (/ exp-reward u2)))
        (current-exp (get experience character))
        (current-energy (get energy character))
      )
      (asserts! (>= quest-pool reward-amount) ERR-STAKING-REWARD-POOL-EMPTY)
      
      (try! (as-contract (stx-transfer? reward-amount tx-sender owner)))
      (var-set quest-reward-pool (- quest-pool reward-amount))
      
      (map-set character-data token-id
        (merge character
          {
            experience: (+ current-exp exp-amount),
            energy: (+ current-energy u10)
          }
        )
      )
      
      (map-delete character-quests token-id)
      (ok quest-success)
    )
  )
)

(define-public (create-quest-template (quest-type (string-ascii 20)) (difficulty uint) (duration uint) (required-stat uint) (stat-type (string-ascii 20)) (base-reward uint) (exp-reward uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set quest-templates quest-type
      {
        difficulty: difficulty,
        duration: duration,
        required-stat: required-stat,
        stat-type: stat-type,
        base-reward: base-reward,
        exp-reward: exp-reward
      }
    )
    (ok true)
  )
)

(define-public (fund-quest-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set quest-reward-pool (+ (var-get quest-reward-pool) amount))
    (ok true)
  )
)

(define-public (toggle-quest-system)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set quest-enabled (not (var-get quest-enabled)))
    (ok true)
  )
)

(define-public (mint-equipment (equipment-name (string-ascii 50)) (equipment-type (string-ascii 20)) (rarity (string-ascii 20)) (strength-bonus uint) (agility-bonus uint) (intelligence-bonus uint) (luck-bonus uint))
  (let
    (
      (equipment-id (+ (var-get last-equipment-id) u1))
      (mint-cost (var-get equipment-mint-price))
    )
    (try! (stx-transfer? mint-cost tx-sender CONTRACT-OWNER))
    (try! (nft-mint? equipment-nft equipment-id tx-sender))
    
    (map-set equipment-data equipment-id
      {
        name: equipment-name,
        equipment-type: equipment-type,
        rarity: rarity,
        strength-bonus: strength-bonus,
        agility-bonus: agility-bonus,
        intelligence-bonus: intelligence-bonus,
        luck-bonus: luck-bonus,
        creator: tx-sender
      }
    )
    
    (var-set last-equipment-id equipment-id)
    (ok equipment-id)
  )
)

(define-public (equip-item (token-id uint) (equipment-id uint))
  (let
    (
      (character-owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (item-owner (unwrap! (nft-get-owner? equipment-nft equipment-id) ERR-EQUIPMENT-NOT-FOUND))
      (equipment (unwrap! (map-get? equipment-data equipment-id) ERR-EQUIPMENT-NOT-FOUND))
      (equipment-type (get equipment-type equipment))
      (current-equipment (default-to {weapon: none, armor: none, accessory: none} (map-get? character-equipment token-id)))
    )
    (asserts! (is-eq tx-sender character-owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-eq tx-sender item-owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-none (map-get? equipment-owner equipment-id)) ERR-ITEM-ALREADY-EQUIPPED)
    
    (asserts! (or (is-eq equipment-type "weapon") (or (is-eq equipment-type "armor") (is-eq equipment-type "accessory"))) ERR-WRONG-EQUIPMENT-TYPE)
    
    (if (is-eq equipment-type "weapon")
      (asserts! (is-none (get weapon current-equipment)) ERR-SLOT-OCCUPIED)
      (if (is-eq equipment-type "armor")
        (asserts! (is-none (get armor current-equipment)) ERR-SLOT-OCCUPIED)
        (asserts! (is-none (get accessory current-equipment)) ERR-SLOT-OCCUPIED)
      )
    )
    
    (map-set character-equipment token-id
      (if (is-eq equipment-type "weapon")
        (merge current-equipment {weapon: (some equipment-id)})
        (if (is-eq equipment-type "armor")
          (merge current-equipment {armor: (some equipment-id)})
          (merge current-equipment {accessory: (some equipment-id)})
        )
      )
    )
    
    (map-set equipment-owner equipment-id token-id)
    (ok true)
  )
)

(define-public (unequip-item (token-id uint) (equipment-type (string-ascii 20)))
  (let
    (
      (character-owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
      (current-equipment (unwrap! (map-get? character-equipment token-id) ERR-EQUIPMENT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender character-owner) ERR-NOT-TOKEN-OWNER)
    
    (if (is-eq equipment-type "weapon")
      (let ((weapon-id (unwrap! (get weapon current-equipment) ERR-EQUIPMENT-NOT-FOUND)))
        (map-delete equipment-owner weapon-id)
        (map-set character-equipment token-id
          (merge current-equipment {weapon: none})
        )
        (ok weapon-id)
      )
      (if (is-eq equipment-type "armor")
        (let ((armor-id (unwrap! (get armor current-equipment) ERR-EQUIPMENT-NOT-FOUND)))
          (map-delete equipment-owner armor-id)
          (map-set character-equipment token-id
            (merge current-equipment {armor: none})
          )
          (ok armor-id)
        )
        (if (is-eq equipment-type "accessory")
          (let ((accessory-id (unwrap! (get accessory current-equipment) ERR-EQUIPMENT-NOT-FOUND)))
            (map-delete equipment-owner accessory-id)
            (map-set character-equipment token-id
              (merge current-equipment {accessory: none})
            )
            (ok accessory-id)
          )
          ERR-WRONG-EQUIPMENT-TYPE
        )
      )
    )
  )
)

(define-public (transfer-equipment (equipment-id uint) (sender principal) (recipient principal))
  (let
    (
      (equipped-to (map-get? equipment-owner equipment-id))
    )
    (asserts! (is-eq tx-sender sender) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-none equipped-to) ERR-ITEM-ALREADY-EQUIPPED)
    (nft-transfer? equipment-nft equipment-id sender recipient)
  )
)

(define-public (set-equipment-mint-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set equipment-mint-price new-price)
    (ok true)
  )
)

(define-public (withdraw-earnings)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (try! (stx-transfer? (stx-get-balance (as-contract tx-sender)) (as-contract tx-sender) CONTRACT-OWNER))
    (ok true)
  )
)

(define-public (set-default-royalty (recipient principal) (bps uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (<= bps u1000) ERR-WRONG-COMMISSION)
    (var-set default-royalty-recipient recipient)
    (var-set default-royalty-bps bps)
    (ok true)
  )
)

(define-public (set-token-royalty (token-id uint) (recipient principal) (bps uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (<= bps u1000) ERR-WRONG-COMMISSION)
    (map-set token-royalty token-id { recipient: recipient, bps: bps })
    (ok true)
  )
)

(define-public (clear-token-royalty (token-id uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? character-nft token-id) ERR-NFT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
    (map-delete token-royalty token-id)
    (ok true)
  )
)
