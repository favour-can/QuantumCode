;; title: QuantumCode - Quantum Computing IP Registry
;; version: 1.0.0
;; summary: A registry for tokenizing quantum computing algorithms and quantum circuit designs as high-value IP
;; description: This contract implements a non-fungible token (NFT) standard for representing ownership
;;              of quantum computing algorithms and quantum circuit designs. Each token represents unique
;;              intellectual property with associated metadata.

;; traits
;; Note: SIP-009 NFT trait implementation
;; The contract implements all required SIP-009 functions for NFT compatibility

;; token definitions
(define-non-fungible-token quantum-ip uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-metadata (err u104))
(define-constant err-transfer-failed (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-already-verified (err u107))

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var registry-paused bool false)

;; data maps
;; Store quantum IP metadata
(define-map quantum-ip-metadata
    uint
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        ip-type: (string-ascii 50),  ;; "algorithm" or "circuit"
        algorithm-hash: (buff 32),    ;; Hash of the algorithm/circuit for verification
        uri: (string-ascii 256),      ;; URI to detailed documentation
        creator: principal,
        created-at: uint,
        complexity-level: uint,       ;; 1-10 scale
        qubit-count: uint,            ;; Number of qubits required
        verified: bool                ;; Verification status
    }
)

;; Store licensing information
(define-map ip-licenses
    uint
    {
        license-type: (string-ascii 50),  ;; e.g., "exclusive", "non-exclusive", "open-source"
        royalty-percentage: uint,          ;; Percentage in basis points (100 = 1%)
        terms-uri: (string-ascii 256)
    }
)

;; Track verification by authorized verifiers
(define-map authorized-verifiers principal bool)

;; Track token ownership history count
(define-map ownership-history uint uint)

;; public functions

;; Mint a new quantum IP token
(define-public (mint-quantum-ip
    (name (string-ascii 100))
    (description (string-utf8 500))
    (ip-type (string-ascii 50))
    (algorithm-hash (buff 32))
    (uri (string-ascii 256))
    (complexity-level uint)
    (qubit-count uint)
    (license-type (string-ascii 50))
    (royalty-percentage uint)
    (terms-uri (string-ascii 256)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        ;; Check if registry is paused
        (asserts! (not (var-get registry-paused)) err-owner-only)

        ;; Validate inputs
        (asserts! (and (> (len name) u0) (> (len description) u0)) err-invalid-metadata)
        (asserts! (or (is-eq ip-type "algorithm") (is-eq ip-type "circuit")) err-invalid-metadata)
        (asserts! (and (>= complexity-level u1) (<= complexity-level u10)) err-invalid-metadata)
        (asserts! (> qubit-count u0) err-invalid-metadata)
        (asserts! (<= royalty-percentage u10000) err-invalid-metadata) ;; Max 100%

        ;; Mint the NFT
        (try! (nft-mint? quantum-ip token-id tx-sender))

        ;; Store metadata
        (map-set quantum-ip-metadata token-id {
            name: name,
            description: description,
            ip-type: ip-type,
            algorithm-hash: algorithm-hash,
            uri: uri,
            creator: tx-sender,
            created-at: stacks-block-height,
            complexity-level: complexity-level,
            qubit-count: qubit-count,
            verified: false
        })

        ;; Store license information
        (map-set ip-licenses token-id {
            license-type: license-type,
            royalty-percentage: royalty-percentage,
            terms-uri: terms-uri
        })

        ;; Initialize ownership history
        (map-set ownership-history token-id u1)

        ;; Update last token ID
        (var-set last-token-id token-id)

        (ok token-id)
    )
)

;; Transfer quantum IP token
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (is-eq (unwrap! (nft-get-owner? quantum-ip token-id) err-token-not-found) sender) err-not-token-owner)

        ;; Update ownership history count
        (map-set ownership-history token-id
            (+ (default-to u0 (map-get? ownership-history token-id)) u1))

        (nft-transfer? quantum-ip token-id sender recipient)
    )
)

;; Verify quantum IP (only by authorized verifiers)
(define-public (verify-quantum-ip (token-id uint))
    (let
        (
            (metadata (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found))
        )
        ;; Check if caller is authorized verifier
        (asserts! (default-to false (map-get? authorized-verifiers tx-sender)) err-owner-only)

        ;; Check if not already verified
        (asserts! (not (get verified metadata)) err-already-verified)

        ;; Update verification status
        (map-set quantum-ip-metadata token-id
            (merge metadata { verified: true })
        )

        (ok true)
    )
)

;; Update token URI (only by owner)
(define-public (update-token-uri (token-id uint) (new-uri (string-ascii 256)))
    (let
        (
            (metadata (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found))
            (owner (unwrap! (nft-get-owner? quantum-ip token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)

        (map-set quantum-ip-metadata token-id
            (merge metadata { uri: new-uri })
        )

        (ok true)
    )
)

;; Add authorized verifier (only contract owner)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (only contract owner)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier false)
        (ok true)
    )
)

;; Pause/unpause registry (only contract owner)
(define-public (set-registry-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set registry-paused paused)
        (ok true)
    )
)

;; Burn token (only by owner)
(define-public (burn (token-id uint))
    (let
        (
            (owner (unwrap! (nft-get-owner? quantum-ip token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (nft-burn? quantum-ip token-id owner)
    )
)

;; read only functions

;; Get last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? quantum-ip token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
    (ok (some (get uri (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found))))
)

;; Get quantum IP metadata
(define-read-only (get-quantum-ip-metadata (token-id uint))
    (ok (map-get? quantum-ip-metadata token-id))
)

;; Get license information
(define-read-only (get-license-info (token-id uint))
    (ok (map-get? ip-licenses token-id))
)

;; Check if principal is authorized verifier
(define-read-only (is-verifier (verifier principal))
    (ok (default-to false (map-get? authorized-verifiers verifier)))
)

;; Check if registry is paused
(define-read-only (is-registry-paused)
    (ok (var-get registry-paused))
)

;; Get ownership history count
(define-read-only (get-ownership-history-count (token-id uint))
    (ok (default-to u0 (map-get? ownership-history token-id)))
)

;; Get quantum IP by creator
(define-read-only (get-ip-creator (token-id uint))
    (ok (get creator (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found)))
)

;; Check verification status
(define-read-only (is-verified (token-id uint))
    (ok (get verified (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found)))
)

;; Get algorithm hash for verification
(define-read-only (get-algorithm-hash (token-id uint))
    (ok (get algorithm-hash (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found)))
)

;; Get IP complexity and qubit requirements
(define-read-only (get-ip-specs (token-id uint))
    (let
        (
            (metadata (unwrap! (map-get? quantum-ip-metadata token-id) err-token-not-found))
        )
        (ok {
            complexity-level: (get complexity-level metadata),
            qubit-count: (get qubit-count metadata),
            ip-type: (get ip-type metadata)
        })
    )
)

;; SIP-009 required functions

(define-read-only (get-balance (account principal))
    (ok u0) ;; NFTs don't have traditional balance, this is a placeholder
)

(define-read-only (get-total-supply)
    (ok (var-get last-token-id))
)

(define-read-only (get-decimals)
    (ok u0) ;; NFTs don't have decimals
)

(define-read-only (get-name)
    (ok "QuantumCode IP")
)

(define-read-only (get-symbol)
    (ok "QCIP")
)
