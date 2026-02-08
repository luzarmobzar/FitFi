;; FitFi - Fitness Reward Token
;; A smart contract that rewards users with tokens for verified fitness activities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-user-not-registered (err u103))
(define-constant err-invalid-activity-type (err u104))
(define-constant err-activity-not-found (err u105))
(define-constant err-activity-already-verified (err u106))
(define-constant err-not-verifier (err u107))
(define-constant err-invalid-duration (err u108))
(define-constant err-cannot-verify-own-activity (err u109))

;; Token configuration
(define-constant token-name "FitFi Token")
(define-constant token-symbol "FIT")
(define-constant token-decimals u6)
(define-constant base-reward-per-hour u10000000) ;; 10 FIT tokens (with 6 decimals)
(define-constant verification-bonus-percent u50)

;; Activity type multipliers (in basis points, 10000 = 100%)
(define-constant cardio-multiplier u20000) ;; 2x
(define-constant strength-multiplier u15000) ;; 1.5x
(define-constant flexibility-multiplier u10000) ;; 1x
(define-constant sports-multiplier u20000) ;; 2x

;; Data variables
(define-data-var token-total-supply uint u0)
(define-data-var activity-counter uint u0)
(define-data-var total-users uint u0)
(define-data-var contract-paused bool false)

;; Data maps
(define-map token-balances principal uint)

;; User registration and stats
(define-map users principal {
  registered-at: uint,
  total-activities: uint,
  total-duration: uint,
  total-calories: uint,
  total-tokens-earned: uint,
  is-verifier: bool
})

;; Activity tracking
(define-map activities uint {
  user: principal,
  activity-type: (string-ascii 20),
  duration-minutes: uint,
  calories-burned: uint,
  submitted-at: uint,
  is-verified: bool,
  verified-by: (optional principal),
  verified-at: (optional uint),
  tokens-rewarded: uint
})

;; Helper functions
(define-private (get-balance-or-default (account principal))
  (default-to u0 (map-get? token-balances account))
)

(define-private (is-valid-activity-type (activity-type (string-ascii 20)))
  (or
    (is-eq activity-type "cardio")
    (or
      (is-eq activity-type "strength")
      (or
        (is-eq activity-type "flexibility")
        (is-eq activity-type "sports")
      )
    )
  )
)

(define-private (get-activity-multiplier (activity-type (string-ascii 20)))
  (if (is-eq activity-type "cardio")
    cardio-multiplier
    (if (is-eq activity-type "strength")
      strength-multiplier
      (if (is-eq activity-type "sports")
        sports-multiplier
        flexibility-multiplier
      )
    )
  )
)

(define-private (calculate-base-reward (duration-minutes uint) (activity-type (string-ascii 20)))
  (let (
    (hours (/ duration-minutes u60))
    (remaining-minutes (mod duration-minutes u60))
    (multiplier (get-activity-multiplier activity-type))
  )
    (/
      (* 
        (+ 
          (* hours base-reward-per-hour)
          (/ (* remaining-minutes base-reward-per-hour) u60)
        )
        multiplier
      )
      u10000
    )
  )
)

;; Token functions
(define-private (mint-tokens (recipient principal) (amount uint))
  (begin
    (var-set token-total-supply (+ (var-get token-total-supply) amount))
    (map-set token-balances recipient (+ (get-balance-or-default recipient) amount))
    (ok true)
  )
)

(define-private (transfer-tokens (from principal) (to principal) (amount uint))
  (begin
    (map-set token-balances from (- (get-balance-or-default from) amount))
    (map-set token-balances to (+ (get-balance-or-default to) amount))
    (ok true)
  )
)

;; Public functions

;; User registration
(define-public (register-user)
  (let (
    (user tx-sender)
  )
    (asserts! (is-none (map-get? users user)) (err u200)) ;; User not already registered
    (map-set users user {
      registered-at: stacks-block-height,
      total-activities: u0,
      total-duration: u0,
      total-calories: u0,
      total-tokens-earned: u0,
      is-verifier: false
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Set verifier status (owner only)
(define-public (set-verifier (user principal) (is-verifier bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? users user)) err-user-not-registered)
    (map-set users user (merge (unwrap-panic (map-get? users user)) {
      is-verifier: is-verifier
    }))
    (ok true)
  )
)

;; Submit fitness activity
(define-public (submit-activity (activity-type (string-ascii 20)) (duration-minutes uint) (calories-burned uint))
  (let (
    (user tx-sender)
    (activity-id (+ (var-get activity-counter) u1))
  )
    (asserts! (not (var-get contract-paused)) (err u300)) ;; Contract not paused
    (asserts! (is-some (map-get? users user)) err-user-not-registered)
    (asserts! (is-valid-activity-type activity-type) err-invalid-activity-type)
    (asserts! (> duration-minutes u0) err-invalid-duration)
    
    ;; Calculate reward
    (let (
      (base-reward (calculate-base-reward duration-minutes activity-type))
      (user-data (unwrap-panic (map-get? users user)))
    )
      ;; Store activity
      (map-set activities activity-id {
        user: user,
        activity-type: activity-type,
        duration-minutes: duration-minutes,
        calories-burned: calories-burned,
        submitted-at: stacks-block-height,
        is-verified: false,
        verified-by: none,
        verified-at: none,
        tokens-rewarded: base-reward
      })
      
      ;; Update user stats
      (map-set users user (merge user-data {
        total-activities: (+ (get total-activities user-data) u1),
        total-duration: (+ (get total-duration user-data) duration-minutes),
        total-calories: (+ (get total-calories user-data) calories-burned),
        total-tokens-earned: (+ (get total-tokens-earned user-data) base-reward)
      }))
      
      ;; Mint tokens
      (unwrap-panic (mint-tokens user base-reward))
      
      (var-set activity-counter activity-id)
      (ok activity-id)
    )
  )
)

;; Verify activity (verifiers only)
(define-public (verify-activity (activity-id uint))
  (let (
    (verifier tx-sender)
    (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
    (verifier-data (unwrap! (map-get? users verifier) err-user-not-registered))
  )
    (asserts! (not (var-get contract-paused)) (err u300)) ;; Contract not paused
    (asserts! (get is-verifier verifier-data) err-not-verifier)
    (asserts! (not (is-eq verifier (get user activity-data))) err-cannot-verify-own-activity)
    (asserts! (not (get is-verified activity-data)) err-activity-already-verified)
    
    (let (
      (base-reward (get tokens-rewarded activity-data))
      (verification-bonus (/ (* base-reward verification-bonus-percent) u100))
      (activity-user (get user activity-data))
    )
      ;; Update activity as verified
      (map-set activities activity-id (merge activity-data {
        is-verified: true,
        verified-by: (some verifier),
        verified-at: (some stacks-block-height),
        tokens-rewarded: (+ base-reward verification-bonus)
      }))
      
      ;; Update user stats with bonus
      (let ((user-data (unwrap-panic (map-get? users activity-user))))
        (map-set users activity-user (merge user-data {
          total-tokens-earned: (+ (get total-tokens-earned user-data) verification-bonus)
        }))
      )
      
      ;; Mint verification bonus
      (unwrap-panic (mint-tokens activity-user verification-bonus))
      
      (ok true)
    )
  )
)

;; Emergency pause function (owner only)
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Admin mint function (owner only)
(define-public (admin-mint (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (unwrap-panic (mint-tokens recipient amount))
    (ok true)
  )
)

;; SIP-010 fungible token functions
(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
  (let (
    (from-balance (get-balance-or-default from))
  )
    (asserts! (or (is-eq tx-sender from) (is-eq contract-caller from)) err-not-token-owner)
    (asserts! (<= amount from-balance) err-insufficient-balance)
    
    (unwrap-panic (transfer-tokens from to amount))
    (ok true)
  )
)

(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (account principal))
  (ok (get-balance-or-default account))
)

(define-read-only (get-total-supply)
  (ok (var-get token-total-supply))
)

(define-read-only (get-token-uri)
  (ok none)
)

;; Additional read-only functions
(define-read-only (get-user-stats (user principal))
  (map-get? users user)
)

(define-read-only (get-activity-details (activity-id uint))
  (map-get? activities activity-id)
)

(define-read-only (get-contract-stats)
  (ok {
    total-users: (var-get total-users),
    total-activities: (var-get activity-counter),
    total-token-supply: (var-get token-total-supply),
    contract-owner: contract-owner,
    is-paused: (var-get contract-paused)
  })
)

;; Get top performers (simplified leaderboard)
(define-read-only (get-leaderboard-stats)
  (ok {
    total-users: (var-get total-users),
    total-activities: (var-get activity-counter),
    total-supply: (var-get token-total-supply)
  })
)

;; Activity type statistics
(define-read-only (get-activity-multipliers)
  (ok {
    cardio: cardio-multiplier,
    strength: strength-multiplier,
    flexibility: flexibility-multiplier,
    sports: sports-multiplier
  })
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Get recent activities for a user
(define-read-only (get-recent-activity-count (user principal))
  (let (
    (user-data (map-get? users user))
  )
    (if (is-some user-data)
      (ok (get total-activities (unwrap-panic user-data)))
      (err err-user-not-registered)
    )
  )
)

;; Check if user is registered
(define-read-only (is-user-registered (user principal))
  (is-some (map-get? users user))
)

;; Check if user is verifier
(define-read-only (is-user-verifier (user principal))
  (let (
    (user-data (map-get? users user))
  )
    (if (is-some user-data)
      (get is-verifier (unwrap-panic user-data))
      false
    )
  )
)

;; Get activity count by type for statistics
(define-read-only (get-total-activity-count)
  (var-get activity-counter)
)

;; Calculate potential reward without submitting
(define-read-only (calculate-reward-preview (activity-type (string-ascii 20)) (duration-minutes uint))
  (if (and (is-valid-activity-type activity-type) (> duration-minutes u0))
    (ok (calculate-base-reward duration-minutes activity-type))
    (err err-invalid-activity-type)
  )
)

;; title: fitness-reward-token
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

