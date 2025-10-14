(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-QUOTA-EXCEEDED (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-ALREADY-EXISTS (err u105))
(define-constant ERR-INACTIVE-QUOTA (err u106))
(define-constant ERR-EXPIRED-QUOTA (err u107))
(define-constant ERR-LISTING-NOT-FOUND (err u108))
(define-constant ERR-QUOTA-NOT-LISTED (err u109))
(define-constant ERR-INSUFFICIENT-FUNDS (err u110))
(define-constant ERR-OWN-LISTING (err u111))

(define-non-fungible-token fishing-quota uint)

(define-data-var next-quota-id uint u1)
(define-data-var contract-active bool true)

(define-map fishing-quotas
    { quota-id: uint }
    {
        owner: principal,
        species: (string-ascii 50),
        max-catch-kg: uint,
        current-catch-kg: uint,
        region: (string-ascii 50),
        valid-until: uint,
        active: bool,
        vessel-id: (string-ascii 50)
    }
)

(define-map authorized-verifiers principal bool)

(define-map catch-records
    { record-id: uint }
    {
        quota-id: uint,
        vessel-id: (string-ascii 50),
        catch-kg: uint,
        timestamp: uint,
        location: (string-ascii 100),
        verified: bool,
        verifier: principal
    }
)

(define-map vessel-registrations
    { vessel-id: (string-ascii 50) }
    {
        owner: principal,
        name: (string-ascii 100),
        license: (string-ascii 50),
        active: bool
    }
)

(define-map quota-listings
    { quota-id: uint }
    {
        seller: principal,
        price: uint,
        listed-at: uint
    }
)

(define-data-var next-record-id uint u1)

(define-read-only (get-quota (quota-id uint))
    (map-get? fishing-quotas { quota-id: quota-id })
)

(define-read-only (get-catch-record (record-id uint))
    (map-get? catch-records { record-id: record-id })
)

(define-read-only (get-vessel (vessel-id (string-ascii 50)))
    (map-get? vessel-registrations { vessel-id: vessel-id })
)

(define-read-only (is-authorized-verifier (verifier principal))
    (default-to false (map-get? authorized-verifiers verifier))
)

(define-read-only (get-listing (quota-id uint))
    (map-get? quota-listings { quota-id: quota-id })
)

(define-read-only (get-quota-utilization (quota-id uint))
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
    )
    (ok {
        quota-id: quota-id,
        max-catch: (get max-catch-kg quota-data),
        current-catch: (get current-catch-kg quota-data),
        remaining: (- (get max-catch-kg quota-data) (get current-catch-kg quota-data)),
        utilization-percent: (* (/ (get current-catch-kg quota-data) (get max-catch-kg quota-data)) u100)
    }))
)

(define-public (add-authorized-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (ok (map-set authorized-verifiers verifier true))
    )
)

(define-public (remove-authorized-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (ok (map-delete authorized-verifiers verifier))
    )
)

(define-public (register-vessel (vessel-id (string-ascii 50)) (name (string-ascii 100)) (license (string-ascii 50)))
    (begin
        (asserts! (is-none (get-vessel vessel-id)) ERR-ALREADY-EXISTS)
        (ok (map-set vessel-registrations 
            { vessel-id: vessel-id }
            {
                owner: tx-sender,
                name: name,
                license: license,
                active: true
            }
        ))
    )
)

(define-public (issue-quota 
    (recipient principal) 
    (species (string-ascii 50)) 
    (max-catch-kg uint) 
    (region (string-ascii 50)) 
    (valid-until uint) 
    (vessel-id (string-ascii 50))
)
    (let (
        (quota-id (var-get next-quota-id))
        (vessel-data (unwrap! (get-vessel vessel-id) ERR-NOT-FOUND))
    )
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> max-catch-kg u0) ERR-INVALID-AMOUNT)
        (asserts! (> valid-until stacks-block-height) ERR-INVALID-AMOUNT)
        (asserts! (get active vessel-data) ERR-INACTIVE-QUOTA)
        
        (try! (nft-mint? fishing-quota quota-id recipient))
        
        (map-set fishing-quotas
            { quota-id: quota-id }
            {
                owner: recipient,
                species: species,
                max-catch-kg: max-catch-kg,
                current-catch-kg: u0,
                region: region,
                valid-until: valid-until,
                active: true,
                vessel-id: vessel-id
            }
        )
        
        (var-set next-quota-id (+ quota-id u1))
        (ok quota-id)
    ))
)

(define-public (record-catch 
    (quota-id uint) 
    (vessel-id (string-ascii 50)) 
    (catch-kg uint) 
    (location (string-ascii 100))
)
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
        (record-id (var-get next-record-id))
        (new-total-catch (+ (get current-catch-kg quota-data) catch-kg))
    )
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-UNAUTHORIZED)
        (asserts! (get active quota-data) ERR-INACTIVE-QUOTA)
        (asserts! (<= stacks-block-height (get valid-until quota-data)) ERR-EXPIRED-QUOTA)
        (asserts! (<= new-total-catch (get max-catch-kg quota-data)) ERR-QUOTA-EXCEEDED)
        (asserts! (is-eq vessel-id (get vessel-id quota-data)) ERR-UNAUTHORIZED)
        (asserts! (> catch-kg u0) ERR-INVALID-AMOUNT)
        
        (map-set catch-records
            { record-id: record-id }
            {
                quota-id: quota-id,
                vessel-id: vessel-id,
                catch-kg: catch-kg,
                timestamp: stacks-block-height,
                location: location,
                verified: true,
                verifier: tx-sender
            }
        )
        
        (map-set fishing-quotas
            { quota-id: quota-id }
            (merge quota-data { current-catch-kg: new-total-catch })
        )
        
        (var-set next-record-id (+ record-id u1))
        (ok record-id)
    ))
)

(define-public (transfer-quota (quota-id uint) (new-owner principal))
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
    )
    (begin
        (asserts! (is-eq tx-sender (unwrap! (nft-get-owner? fishing-quota quota-id) ERR-NOT-FOUND)) ERR-UNAUTHORIZED)
        (asserts! (get active quota-data) ERR-INACTIVE-QUOTA)
        
        (try! (nft-transfer? fishing-quota quota-id tx-sender new-owner))
        
        (ok (map-set fishing-quotas
            { quota-id: quota-id }
            (merge quota-data { owner: new-owner })
        ))
    ))
)

(define-public (split-quota (quota-id uint) (split-max-catch uint))
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
        (new-quota-id (var-get next-quota-id))
    )
    (begin
        (asserts! (is-eq tx-sender (get owner quota-data)) ERR-UNAUTHORIZED)
        (asserts! (get active quota-data) ERR-INACTIVE-QUOTA)
        (asserts! (<= stacks-block-height (get valid-until quota-data)) ERR-EXPIRED-QUOTA)
        (asserts! (is-eq (get current-catch-kg quota-data) u0) ERR-INVALID-AMOUNT)
        (asserts! (> split-max-catch u0) ERR-INVALID-AMOUNT)
        (asserts! (< split-max-catch (get max-catch-kg quota-data)) ERR-INVALID-AMOUNT)
        (try! (nft-mint? fishing-quota new-quota-id tx-sender))
        (map-set fishing-quotas
            { quota-id: new-quota-id }
            {
                owner: tx-sender,
                species: (get species quota-data),
                max-catch-kg: split-max-catch,
                current-catch-kg: u0,
                region: (get region quota-data),
                valid-until: (get valid-until quota-data),
                active: true,
                vessel-id: (get vessel-id quota-data)
            }
        )
        (map-set fishing-quotas
            { quota-id: quota-id }
            (merge quota-data { max-catch-kg: (- (get max-catch-kg quota-data) split-max-catch) })
        )
        (var-set next-quota-id (+ new-quota-id u1))
        (ok new-quota-id)
    ))
)

(define-public (deactivate-quota (quota-id uint))
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
    )
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        
        (ok (map-set fishing-quotas
            { quota-id: quota-id }
            (merge quota-data { active: false })
        ))
    ))
)

(define-public (emergency-stop)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (ok (var-set contract-active false))
    )
)

(define-public (resume-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (ok (var-set contract-active true))
    )
)

(define-public (list-quota-for-sale (quota-id uint) (price uint))
    (let (
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
    )
    (begin
        (asserts! (is-eq tx-sender (get owner quota-data)) ERR-UNAUTHORIZED)
        (asserts! (get active quota-data) ERR-INACTIVE-QUOTA)
        (asserts! (<= stacks-block-height (get valid-until quota-data)) ERR-EXPIRED-QUOTA)
        (asserts! (> price u0) ERR-INVALID-AMOUNT)
        (asserts! (is-none (get-listing quota-id)) ERR-ALREADY-EXISTS)
        (ok (map-set quota-listings
            { quota-id: quota-id }
            {
                seller: tx-sender,
                price: price,
                listed-at: stacks-block-height
            }
        ))
    ))
)

(define-public (buy-quota (quota-id uint))
    (let (
        (listing-data (unwrap! (get-listing quota-id) ERR-LISTING-NOT-FOUND))
        (quota-data (unwrap! (get-quota quota-id) ERR-NOT-FOUND))
        (price (get price listing-data))
        (seller (get seller listing-data))
    )
    (begin
        (asserts! (not (is-eq tx-sender seller)) ERR-OWN-LISTING)
        (asserts! (get active quota-data) ERR-INACTIVE-QUOTA)
        (asserts! (<= stacks-block-height (get valid-until quota-data)) ERR-EXPIRED-QUOTA)
        (try! (stx-transfer? price tx-sender seller))
        (try! (nft-transfer? fishing-quota quota-id seller tx-sender))
        (map-delete quota-listings { quota-id: quota-id })
        (ok (map-set fishing-quotas
            { quota-id: quota-id }
            (merge quota-data { owner: tx-sender })
        ))
    ))
)

(define-public (cancel-listing (quota-id uint))
    (let (
        (listing-data (unwrap! (get-listing quota-id) ERR-LISTING-NOT-FOUND))
    )
    (begin
        (asserts! (is-eq tx-sender (get seller listing-data)) ERR-UNAUTHORIZED)
        (ok (map-delete quota-listings { quota-id: quota-id }))
    ))
)

(define-read-only (get-contract-info)
    (ok {
        owner: CONTRACT-OWNER,
        next-quota-id: (var-get next-quota-id),
        next-record-id: (var-get next-record-id),
        active: (var-get contract-active)
    })
)
