

(define-non-fungible-token character-nft uint)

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

(define-data-var last-token-id uint u0)
(define-data-var mint-price uint u1000000)
(define-data-var commission uint u250)
(define-data-var max-supply uint u10000)
(define-data-var base-uri (string-ascii 256) "https://api.character-nft.com/metadata/")
(define-data-var staking-reward-pool uint u100000000)
(define-data-var daily-reward-rate uint u1000)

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
    creator: principal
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

(define-map character-staking
  uint
  {
    staker: principal,
    stake-time: uint,
    last-claim: uint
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

(define-read-only (get-character-staking (token-id uint))
  (ok (map-get? character-staking token-id))
)

(define-read-only (get-staking-reward-pool)
  (ok (var-get staking-reward-pool))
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
          creator: tx-sender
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

(define-public (withdraw-earnings)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (try! (stx-transfer? (stx-get-balance (as-contract tx-sender)) (as-contract tx-sender) CONTRACT-OWNER))
    (ok true)
  )
)
