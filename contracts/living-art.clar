;; Living Art NFT Contract
;; Artwork changes color/shape based on Bitcoin's mempool activity

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-MEMPOOL-DATA (err u103))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; NFT definition
(define-non-fungible-token living-art uint)

;; Data variables
(define-data-var last-token-id uint u0)
(define-data-var mempool-congestion-level uint u0) ;; 0-100 scale

;; Data maps
;; Store NFT metadata
(define-map nft-metadata
    uint
    {
        owner: principal,
        color-state: (string-ascii 20),
        shape-state: (string-ascii 20),
        creation-block: uint,
        last-update-block: uint
    }
)

;; Store mempool snapshots for historical reference
(define-map mempool-history
    uint ;; block height
    {
        congestion-level: uint,
        timestamp: uint
    }
)

;; Private helper functions

;; Calculate color based on mempool congestion
;; 0-25: Blue (calm)
;; 26-50: Green (moderate)
;; 51-75: Yellow (busy)
;; 76-100: Red (congested)
(define-private (get-color-from-congestion (congestion uint))
    (if (<= congestion u25)
        "blue"
        (if (<= congestion u50)
            "green"
            (if (<= congestion u75)
                "yellow"
                "red"
            )
        )
    )
)

;; Calculate shape based on mempool congestion
;; 0-33: Circle (smooth flow)
;; 34-66: Square (stable)
;; 67-100: Spike (chaotic)
(define-private (get-shape-from-congestion (congestion uint))
    (if (<= congestion u33)
        "circle"
        (if (<= congestion u66)
            "square"
            "spike"
        )
    )
)

;; Public functions

;; Mint a new Living Art NFT
(define-public (mint)
    (let
        (
            (new-token-id (+ (var-get last-token-id) u1))
            (current-congestion (var-get mempool-congestion-level))
        )
        ;; Mint the NFT
        (try! (nft-mint? living-art new-token-id tx-sender))

        ;; Store metadata
        (map-set nft-metadata new-token-id
            {
                owner: tx-sender,
                color-state: (get-color-from-congestion current-congestion),
                shape-state: (get-shape-from-congestion current-congestion),
                creation-block: block-height,
                last-update-block: block-height
            }
        )

        ;; Update token ID counter
        (var-set last-token-id new-token-id)

        (ok new-token-id)
    )
)

;; Transfer NFT to another address
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        ;; Check ownership
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)

        ;; Transfer the NFT
        (try! (nft-transfer? living-art token-id sender recipient))

        ;; Update metadata owner
        (match (map-get? nft-metadata token-id)
            metadata (map-set nft-metadata token-id (merge metadata { owner: recipient }))
            false
        )

        (ok true)
    )
)

;; Update mempool congestion level (only contract owner or authorized oracle)
;; In a real implementation, this would be called by a Chainlink oracle or similar
(define-public (update-mempool-congestion (new-level uint))
    (begin
        ;; Only contract owner can update (in production, use oracle)
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        ;; Validate congestion level (0-100)
        (asserts! (<= new-level u100) ERR-INVALID-MEMPOOL-DATA)

        ;; Update global congestion level
        (var-set mempool-congestion-level new-level)

        ;; Record in history
        (map-set mempool-history block-height
            {
                congestion-level: new-level,
                timestamp: block-height
            }
        )

        (ok true)
    )
)

;; Refresh artwork state based on current mempool conditions
(define-public (refresh-artwork (token-id uint))
    (let
        (
            (current-congestion (var-get mempool-congestion-level))
            (metadata (unwrap! (map-get? nft-metadata token-id) ERR-NOT-FOUND))
        )
        ;; Update the artwork's color and shape based on current mempool
        (map-set nft-metadata token-id
            (merge metadata
                {
                    color-state: (get-color-from-congestion current-congestion),
                    shape-state: (get-shape-from-congestion current-congestion),
                    last-update-block: block-height
                }
            )
        )

        (ok {
            color: (get-color-from-congestion current-congestion),
            shape: (get-shape-from-congestion current-congestion)
        })
    )
)

;; Read-only functions

;; Get NFT owner
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? living-art token-id))
)

;; Get artwork metadata
(define-read-only (get-artwork-state (token-id uint))
    (map-get? nft-metadata token-id)
)

;; Get current mempool congestion level
(define-read-only (get-mempool-congestion)
    (ok (var-get mempool-congestion-level))
)

;; Get mempool history at specific block
(define-read-only (get-mempool-history (block-height-query uint))
    (map-get? mempool-history block-height-query)
)

;; Get total supply
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get current artwork appearance without updating
(define-read-only (preview-artwork (token-id uint))
    (let
        (
            (current-congestion (var-get mempool-congestion-level))
        )
        (ok {
            color: (get-color-from-congestion current-congestion),
            shape: (get-shape-from-congestion current-congestion),
            congestion-level: current-congestion
        })
    )
)
