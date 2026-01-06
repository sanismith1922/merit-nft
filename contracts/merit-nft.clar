;; MeritNFT - Learning Performance NFT System
;; A smart contract for minting and managing academic achievement NFTs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-not-owner (err u102))
(define-constant err-invalid-recipient (err u103))
(define-constant err-already-authorized (err u104))
(define-constant err-minter-not-found (err u105))
(define-constant err-invalid-type (err u106))

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var total-supply uint u0)
(define-data-var current-contract-owner principal contract-owner)

;; Achievement Types
(define-constant achievement-type-academic-excellence "academic-excellence")
(define-constant achievement-type-course-completion "course-completion")
(define-constant achievement-type-research "research-contribution")
(define-constant achievement-type-leadership "leadership")
(define-constant achievement-type-extracurricular "extracurricular")

;; Data Maps
;; Map NFT token ID to owner principal
(define-map nft-owners uint principal)

;; Map NFT token ID to metadata
(define-map nft-metadata
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    achievement-type: (string-ascii 50),
    achievement-date: uint,
    minted-by: principal,
    mint-date: uint
  }
)

;; Map user principal to list of owned NFT IDs
(define-map user-nfts principal (list 100 uint))

;; Map to track authorized minters
(define-map authorized-minters principal bool)

;; Initialize contract owner as authorized minter
(map-set authorized-minters contract-owner true)

;; Private Functions

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender (var-get current-contract-owner))
)

;; Check if caller is authorized minter
(define-private (is-authorized-minter-check)
  (default-to false (map-get? authorized-minters tx-sender))
)

;; Validate achievement type
(define-private (is-valid-achievement-type (achievement-type (string-ascii 50)))
  (or
    (is-eq achievement-type achievement-type-academic-excellence)
    (or
      (is-eq achievement-type achievement-type-course-completion)
      (or
        (is-eq achievement-type achievement-type-research)
        (or
          (is-eq achievement-type achievement-type-leadership)
          (is-eq achievement-type achievement-type-extracurricular)
        )
      )
    )
  )
)

;; Add NFT to user's collection
(define-private (add-nft-to-user (user principal) (token-id uint))
  (let
    (
      (current-nfts (default-to (list) (map-get? user-nfts user)))
    )
    (map-set user-nfts user (unwrap-panic (as-max-len? (append current-nfts token-id) u100)))
  )
)

;; Remove NFT from user's collection
(define-private (remove-nft-from-user (user principal) (token-id uint))
  (let
    (
      (current-nfts (default-to (list) (map-get? user-nfts user)))
      (filtered-nfts (filter is-not-token-id current-nfts))
    )
    (map-set user-nfts user filtered-nfts)
  )
)

;; Helper function for filtering
(define-private (is-not-token-id (id uint))
  (not (is-eq id (var-get last-token-id)))
)

;; Public Functions

;; Mint a new Merit NFT
(define-public (mint-merit-nft
  (recipient principal)
  (title (string-ascii 100))
  (description (string-ascii 500))
  (achievement-type (string-ascii 50))
  (achievement-date uint)
)
  (let
    (
      (new-token-id (+ (var-get last-token-id) u1))
    )
    ;; Verify caller is authorized minter
    (asserts! (is-authorized-minter-check) err-unauthorized)
    
    ;; Verify achievement type is valid
    (asserts! (is-valid-achievement-type achievement-type) err-invalid-type)
    
    ;; Verify recipient is valid
    (asserts! (not (is-eq recipient (as-contract tx-sender))) err-invalid-recipient)
    
    ;; Set NFT owner
    (map-set nft-owners new-token-id recipient)
    
    ;; Set NFT metadata
    (map-set nft-metadata new-token-id {
      title: title,
      description: description,
      achievement-type: achievement-type,
      achievement-date: achievement-date,
      minted-by: tx-sender,
      mint-date: stacks-block-height
    })
    
    ;; Add NFT to user's collection
    (add-nft-to-user recipient new-token-id)
    
    ;; Update counters
    (var-set last-token-id new-token-id)
    (var-set total-supply (+ (var-get total-supply) u1))
    
    (ok new-token-id)
  )
)

;; Transfer NFT to another user
(define-public (transfer-nft (token-id uint) (recipient principal))
  (let
    (
      (current-owner (unwrap! (map-get? nft-owners token-id) err-not-found))
    )
    ;; Verify caller is current owner
    (asserts! (is-eq tx-sender current-owner) err-not-owner)
    
    ;; Verify recipient is valid
    (asserts! (not (is-eq recipient (as-contract tx-sender))) err-invalid-recipient)
    (asserts! (not (is-eq recipient current-owner)) err-invalid-recipient)
    
    ;; Remove NFT from current owner
    (remove-nft-from-user current-owner token-id)
    
    ;; Add NFT to new owner
    (add-nft-to-user recipient token-id)
    
    ;; Update owner mapping
    (map-set nft-owners token-id recipient)
    
    (ok true)
  )
)

;; Burn NFT (permanently destroy)
(define-public (burn-nft (token-id uint))
  (let
    (
      (current-owner (unwrap! (map-get? nft-owners token-id) err-not-found))
    )
    ;; Verify caller is current owner
    (asserts! (is-eq tx-sender current-owner) err-not-owner)
    
    ;; Remove NFT from owner's collection
    (remove-nft-from-user current-owner token-id)
    
    ;; Delete NFT data
    (map-delete nft-owners token-id)
    (map-delete nft-metadata token-id)
    
    ;; Update total supply
    (var-set total-supply (- (var-get total-supply) u1))
    
    (ok true)
  )
)

;; Add authorized minter (contract owner only)
(define-public (add-authorized-minter (minter principal))
  (begin
    ;; Verify caller is contract owner
    (asserts! (is-contract-owner) err-unauthorized)
    
    ;; Verify minter is not already authorized
    (asserts! (not (default-to false (map-get? authorized-minters minter))) err-already-authorized)
    
    ;; Add minter
    (map-set authorized-minters minter true)
    
    (ok true)
  )
)

;; Remove authorized minter (contract owner only)
(define-public (remove-authorized-minter (minter principal))
  (begin
    ;; Verify caller is contract owner
    (asserts! (is-contract-owner) err-unauthorized)
    
    ;; Verify minter exists
    (asserts! (default-to false (map-get? authorized-minters minter)) err-minter-not-found)
    
    ;; Prevent removing contract owner
    (asserts! (not (is-eq minter (var-get current-contract-owner))) err-unauthorized)
    
    ;; Remove minter
    (map-delete authorized-minters minter)
    
    (ok true)
  )
)

;; Update contract owner (current owner only)
(define-public (update-contract-owner (new-owner principal))
  (begin
    ;; Verify caller is current contract owner
    (asserts! (is-contract-owner) err-unauthorized)
    
    ;; Verify new owner is valid
    (asserts! (not (is-eq new-owner (as-contract tx-sender))) err-invalid-recipient)
    
    ;; Remove old owner from authorized minters if they exist
    (map-delete authorized-minters (var-get current-contract-owner))
    
    ;; Add new owner as authorized minter
    (map-set authorized-minters new-owner true)
    
    ;; Update contract owner
    (var-set current-contract-owner new-owner)
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get NFT owner
(define-read-only (get-owner (token-id uint))
  (ok (map-get? nft-owners token-id))
)

;; Get NFT metadata
(define-read-only (get-nft-metadata (token-id uint))
  (ok (map-get? nft-metadata token-id))
)

;; Get all NFTs owned by a user
(define-read-only (get-user-nfts (user principal))
  (ok (default-to (list) (map-get? user-nfts user)))
)

;; Get total supply of NFTs
(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

;; Get last minted token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Check if principal is authorized minter
(define-read-only (is-authorized-minter (minter principal))
  (ok (default-to false (map-get? authorized-minters minter)))
)

;; Get current contract owner
(define-read-only (get-contract-owner)
  (ok (var-get current-contract-owner))
)

;; Get NFT count for a user
(define-read-only (get-user-nft-count (user principal))
  (ok (len (default-to (list) (map-get? user-nfts user))))
)

;; Check if NFT exists
(define-read-only (nft-exists (token-id uint))
  (ok (is-some (map-get? nft-owners token-id)))
)

;; Get achievement details by token ID
(define-read-only (get-achievement-details (token-id uint))
  (let
    (
      (metadata (unwrap! (map-get? nft-metadata token-id) err-not-found))
      (owner (unwrap! (map-get? nft-owners token-id) err-not-found))
    )
    (ok {
      owner: owner,
      title: (get title metadata),
      description: (get description metadata),
      achievement-type: (get achievement-type metadata),
      achievement-date: (get achievement-date metadata),
      minted-by: (get minted-by metadata),
      mint-date: (get mint-date metadata)
    })
  )
)

;; Verify ownership
(define-read-only (verify-owner (token-id uint) (claimed-owner principal))
  (ok (is-eq (some claimed-owner) (map-get? nft-owners token-id)))
)

;; title: merit-nft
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

