;; sonic-crystalline-matrix
;; 
;; Advanced framework for managing quantum harmonic entities across distributed nodes
;; Enables entity registration, ownership transfers, and dimensional cluster curation
;; Engineered with Clarity for maximum transparency and decentralized governance

;; 
;; Global Registry State Trackers

(define-data-var total-harmonic-entities uint u0)        ;; Counter for all registered harmonic entities
(define-data-var total-dimensional-clusters uint u0)     ;; Counter for all established dimensional clusters

;; System Response Constants & Authority Framework

(define-constant VAULT-OVERSEER tx-sender)               ;; Primary system authority designation
(define-constant RESPONSE-ENTITY-NOT-FOUND (err u301))   ;; Entity retrieval failure response
(define-constant RESPONSE-ENTITY-DUPLICATE (err u302))   ;; Duplicate entity creation attempt response
(define-constant RESPONSE-INVALID-IDENTIFIER (err u303)) ;; Malformed identifier validation response
(define-constant RESPONSE-DURATION-OUT-OF_BOUNDS (err u304)) ;; Duration parameter validation failure
(define-constant RESPONSE-UNAUTHORIZED-ACCESS (err u305))     ;; Insufficient permissions response
(define-constant RESPONSE-ACCESS-DENIED (err u306))          ;; Access request rejection response
(define-constant RESPONSE-ADMIN-PRIVILEGES-REQUIRED (err u307)) ;; Administrative access requirement response
(define-constant RESPONSE-OPERATION-PROHIBITED (err u308))      ;; Forbidden operation attempt response


;; Core Entity Structure Mappings


;; Primary harmonic entity repository
(define-map harmonic-entity-vault
    {entity-key: uint}  ;; Unique entity identification key
    {
        entity-label: (string-ascii 64),        ;; Entity designation label
        originator-name: (string-ascii 32),     ;; Original creator identification
        current-custodian: principal,           ;; Present ownership authority
        temporal-duration: uint,                ;; Duration in temporal units
        genesis-block: uint,                    ;; Registration block timestamp
        classification-type: (string-ascii 32), ;; Entity category classification
        metadata-descriptors: (list 8 (string-ascii 24))  ;; Searchable metadata elements
    }
)

;; Entity access authorization matrix
(define-map authorization-matrix
    {target-entity: uint, requesting-node: principal}  ;; Entity and requester mapping
    {permission-status: bool}  ;; Authorization permission state
)

;; Historical access grant tracking
(define-map authorization-ledger
    {entity-ref: uint, authorizer: principal, beneficiary: principal}  ;; Grant relationship mapping
    {
        authorization-genesis: uint,    ;; Initial grant block
        authorization-termination: uint, ;; Termination block (zero if active)
        authorization-active: bool       ;; Current authorization state
    }
)

;; Entity evaluation and feedback repository
(define-map entity-evaluation-data
    {entity-ref: uint, assessor: principal}  ;; Entity and evaluator mapping
    {
        assessment-value: uint,                        ;; Numerical assessment (1-5 scale)
        assessment-notes: (optional (string-ascii 256)), ;; Optional textual assessment
        latest-assessment-block: uint,                 ;; Most recent assessment block
        initial-assessment-block: uint                 ;; First assessment block
    }
)

;; Aggregate evaluation metrics
(define-map evaluation-aggregates
    {entity-ref: uint}  ;; Entity reference key
    {
        total-assessments: uint,       ;; Count of all assessments
        final-assessment-block: uint   ;; Block of most recent assessment
    }
)

;; Personal entity collection management
(define-map curator-collection-indices
    {node-curator: principal}  ;; Curator identification
    {most-recent-collection: uint}  ;; Latest collection identifier
)

;; Individual collection metadata storage
(define-map personal-entity-collections
    {collection-owner: principal, collection-index: uint}  ;; Owner and collection mapping
    {
        collection-designation: (string-ascii 64),    ;; Collection name
        collection-synopsis: (string-ascii 128),      ;; Collection description
        establishment-block: uint,                    ;; Creation timestamp
        last-modification-block: uint,                ;; Last update timestamp
        entity-count: uint,                           ;; Number of entities in collection
        public-visibility: bool                       ;; Public access flag
    }
)

;; Collection entity membership tracking
(define-map collection-entity-registry
    {owner-node: principal, collection-ref: uint, entity-ref: uint}  ;; Collection membership key
    {
        inclusion-block: uint,     ;; Block when entity was added
        arrangement-position: uint ;; Position within collection sequence
    }
)

;; Dimensional cluster framework
(define-map dimensional-cluster-vault
    {cluster-identifier: uint}  ;; Cluster unique identifier
    {
        cluster-designation: (string-ascii 64),      ;; Cluster title
        cluster-synopsis: (string-ascii 256),        ;; Cluster description
        cluster-architect: principal,                ;; Cluster creator
        thematic-classification: (string-ascii 32),  ;; Cluster theme
        establishment-timestamp: uint,               ;; Creation block
        revision-timestamp: uint,                    ;; Last modification block
        entity-population: uint,                     ;; Entity count
        cooperative-mode: bool                       ;; Collaboration enabled
    }
)

;; Cluster participation management
(define-map cluster-participation-registry
    {cluster-ref: uint, participant-node: principal}  ;; Cluster and participant mapping
    {
        participation-active: bool,  ;; Active participation status
        entry-timestamp: uint,       ;; Participation start block
        architect-designation: bool  ;; Founder status flag
    }
)

;; Cluster entity composition tracking
(define-map cluster-entity-composition
    {cluster-ref: uint, entity-ref: uint}  ;; Cluster and entity mapping
    {
        contributing-node: principal, ;; Node that added entity
        integration-timestamp: uint   ;; Block when entity was integrated
    }
)


;; Internal Validation & Utility Functions


;; Validates entity existence in vault
(define-private (validate-entity-presence (target-entity uint))
    (is-some (map-get? harmonic-entity-vault {entity-key: target-entity}))
)

;; Confirms custodial rights for specified entity
(define-private (validate-custodial-authority (target-entity uint) (requesting-node principal))
    (match (map-get? harmonic-entity-vault {entity-key: target-entity})
        entity-record (is-eq (get current-custodian entity-record) requesting-node)
        false
    )
)

;; Extracts temporal duration from entity record
(define-private (extract-entity-duration (target-entity uint))
    (default-to u0 
        (get temporal-duration 
            (map-get? harmonic-entity-vault {entity-key: target-entity})
        )
    )
)

;; Validates individual metadata descriptor format
(define-private (validate-single-descriptor (metadata-element (string-ascii 24)))
    (and 
        (> (len metadata-element) u0)
        (< (len metadata-element) u25)
    )
)

;; Validates complete metadata descriptor collection
(define-private (validate-descriptor-collection (metadata-list (list 8 (string-ascii 24))))
    (and
        (> (len metadata-list) u0)
        (<= (len metadata-list) u8)
        (is-eq (len (filter validate-single-descriptor metadata-list)) (len metadata-list))
    )
)

;; Retrieves most recent collection index for curator
(define-private (fetch-current-collection-index (node-curator principal))
    (get most-recent-collection (default-to {most-recent-collection: u0} 
        (map-get? curator-collection-indices {node-curator: node-curator})))
)

;; Transforms entity identifier for batch processing
(define-private (transform-entity-reference (target-entity uint))
    {entity-ref: target-entity}
)

;; Integrates entity into cluster during batch operations
(define-private (execute-cluster-entity-integration (entity-data {entity-ref: uint}))
    (let
        ((target-entity (get entity-ref entity-data)))
        (and 
            (validate-entity-presence target-entity)
            (map-insert cluster-entity-composition
                {cluster-ref: (var-get total-dimensional-clusters), entity-ref: target-entity}
                {
                    contributing-node: tx-sender,
                    integration-timestamp: block-height
                }
            )
        )
    )
)


;; Primary System Interface Functions


;; Establishes new harmonic entity in quantum vault
(define-public (initialize-harmonic-entity 
        (entity-label (string-ascii 64))
        (originator-name (string-ascii 32))
        (temporal-duration uint)
        (classification-type (string-ascii 32))
        (metadata-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((fresh-entity-key (+ (var-get total-harmonic-entities) u1)))

        ;; Parameter validation protocol
        (asserts! (and (> (len entity-label) u0) (< (len entity-label) u65)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (and (> (len originator-name) u0) (< (len originator-name) u33)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (and (> temporal-duration u0) (< temporal-duration u10000)) RESPONSE-DURATION-OUT-OF_BOUNDS)
        (asserts! (and (> (len classification-type) u0) (< (len classification-type) u33)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection metadata-descriptors) RESPONSE-INVALID-IDENTIFIER)

        ;; Entity registration in primary vault
        (map-insert harmonic-entity-vault
            {entity-key: fresh-entity-key}
            {
                entity-label: entity-label,
                originator-name: originator-name,
                current-custodian: tx-sender,
                temporal-duration: temporal-duration,
                genesis-block: block-height,
                classification-type: classification-type,
                metadata-descriptors: metadata-descriptors
            }
        )

        ;; Establish foundational authorization
        (map-insert authorization-matrix
            {target-entity: fresh-entity-key, requesting-node: tx-sender}
            {permission-status: true}
        )

        ;; Update global entity counter and return identifier
        (var-set total-harmonic-entities fresh-entity-key)
        (ok fresh-entity-key)
    )
)

;; Removes harmonic entity from quantum vault
(define-public (dissolve-harmonic-entity (target-entity uint))
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND)))

        ;; Authority verification protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (is-eq (get current-custodian entity-record) tx-sender) RESPONSE-UNAUTHORIZED-ACCESS)

        ;; Entity dissolution process
        (map-delete harmonic-entity-vault {entity-key: target-entity})
        (map-delete authorization-matrix {target-entity: target-entity, requesting-node: tx-sender})
        (ok true)
    )
)

;; Transfers custodial authority to designated recipient
(define-public (transfer-custodial-rights (target-entity uint) (designated-recipient principal))
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND)))

        ;; Authorization verification protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (is-eq (get current-custodian entity-record) tx-sender) RESPONSE-UNAUTHORIZED-ACCESS)

        ;; Custodian transfer execution
        (map-set harmonic-entity-vault
            {entity-key: target-entity}
            (merge entity-record {current-custodian: designated-recipient})
        )
        (ok true)
    )
)

;; Modifies existing entity parameters
(define-public (reconfigure-entity-parameters 
        (target-entity uint) 
        (revised-label (string-ascii 64)) 
        (revised-duration uint) 
        (revised-classification (string-ascii 32)) 
        (revised-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND)))

        ;; Authority and parameter validation
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (is-eq (get current-custodian entity-record) tx-sender) RESPONSE-UNAUTHORIZED-ACCESS)
        (asserts! (and (> (len revised-label) u0) (< (len revised-label) u65)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (and (> revised-duration u0) (< revised-duration u10000)) RESPONSE-DURATION-OUT-OF_BOUNDS)
        (asserts! (and (> (len revised-classification) u0) (< (len revised-classification) u33)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection revised-descriptors) RESPONSE-INVALID-IDENTIFIER)

        ;; Entity parameter update execution
        (map-set harmonic-entity-vault
            {entity-key: target-entity}
            (merge entity-record {
                entity-label: revised-label,
                temporal-duration: revised-duration,
                classification-type: revised-classification,
                metadata-descriptors: revised-descriptors
            })
        )
        (ok true)
    )
)

;; Establishes authorization for external node access
(define-public (establish-node-authorization 
        (target-entity uint)
        (beneficiary-node principal)
    )
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND)))

        ;; Authorization validation protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (is-eq (get current-custodian entity-record) tx-sender) RESPONSE-UNAUTHORIZED-ACCESS)
        (asserts! (not (is-eq tx-sender beneficiary-node)) RESPONSE-INVALID-IDENTIFIER)

        ;; Duplicate authorization check
        (asserts! (is-none (map-get? authorization-matrix {target-entity: target-entity, requesting-node: beneficiary-node})) 
                 RESPONSE-ENTITY-DUPLICATE)

        ;; Authorization establishment
        (map-insert authorization-matrix
            {target-entity: target-entity, requesting-node: beneficiary-node}
            {permission-status: true}
        )

        ;; Historical authorization logging
        (map-insert authorization-ledger
            {entity-ref: target-entity, authorizer: tx-sender, beneficiary: beneficiary-node}
            {
                authorization-genesis: block-height,
                authorization-termination: u0,
                authorization-active: true
            }
        )

        (ok true)
    )
)

;; Terminates previously established authorization
(define-public (terminate-node-authorization 
        (target-entity uint)
        (target-beneficiary principal)
    )
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND))
         (authorization-record (unwrap! (map-get? authorization-ledger {entity-ref: target-entity, authorizer: tx-sender, beneficiary: target-beneficiary}) RESPONSE-ENTITY-NOT-FOUND)))

        ;; Authorization validation protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (is-eq (get current-custodian entity-record) tx-sender) RESPONSE-UNAUTHORIZED-ACCESS)
        (asserts! (get authorization-active authorization-record) RESPONSE-ACCESS-DENIED)

        (ok true)
    )
)

;; Records node assessment for harmonic entity
(define-public (register-entity-assessment 
        (target-entity uint)
        (assessment-value uint)
        (assessment-notes (optional (string-ascii 256)))
    )
    (let
        ((entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND))
         (node-authorization (default-to {permission-status: false} (map-get? authorization-matrix {target-entity: target-entity, requesting-node: tx-sender})))
         (prior-assessment (map-get? entity-evaluation-data {entity-ref: target-entity, assessor: tx-sender})))

        ;; Access validation protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (or 
                    (is-eq (get current-custodian entity-record) tx-sender)
                    (get permission-status node-authorization)
                  ) 
                RESPONSE-ACCESS-DENIED)
        (asserts! (and (>= assessment-value u1) (<= assessment-value u5)) RESPONSE-INVALID-IDENTIFIER)

        ;; Assessment notes validation if provided
        (if (is-some assessment-notes)
            (asserts! (and 
                        (> (len (default-to "" assessment-notes)) u0) 
                        (< (len (default-to "" assessment-notes)) u257)
                      ) 
                    RESPONSE-INVALID-IDENTIFIER)
            true
        )

        ;; Assessment data management
        (if (is-some prior-assessment)
            ;; Update existing assessment
            (map-set entity-evaluation-data
                {entity-ref: target-entity, assessor: tx-sender}
                {
                    assessment-value: assessment-value,
                    assessment-notes: assessment-notes,
                    latest-assessment-block: block-height,
                    initial-assessment-block: (get initial-assessment-block (unwrap! prior-assessment RESPONSE-ENTITY-NOT-FOUND))
                }
            )
            ;; Create new assessment record
            (map-insert entity-evaluation-data
                {entity-ref: target-entity, assessor: tx-sender}
                {
                    assessment-value: assessment-value,
                    assessment-notes: assessment-notes,
                    latest-assessment-block: block-height,
                    initial-assessment-block: block-height
                }
            )
        )

        ;; Aggregate statistics update
        (match (map-get? evaluation-aggregates {entity-ref: target-entity})
            current-aggregates (map-set evaluation-aggregates
                {entity-ref: target-entity}
                (merge current-aggregates {
                    total-assessments: (if (is-some prior-assessment) 
                                      (get total-assessments current-aggregates) 
                                      (+ (get total-assessments current-aggregates) u1)),
                    final-assessment-block: block-height
                })
            )
            (map-insert evaluation-aggregates
                {entity-ref: target-entity}
                {
                    total-assessments: u1,
                    final-assessment-block: block-height
                }
            )
        )

        (ok true)
    )
)

;; Integrates entity into personal collection
(define-public (integrate-entity-to-collection 
        (collection-index uint)
        (target-entity uint)
    )
    (let
        ((collection-record (unwrap! (map-get? personal-entity-collections {collection-owner: tx-sender, collection-index: collection-index}) RESPONSE-ENTITY-NOT-FOUND))
         (entity-record (unwrap! (map-get? harmonic-entity-vault {entity-key: target-entity}) RESPONSE-ENTITY-NOT-FOUND))
         (node-authorization (default-to {permission-status: false} (map-get? authorization-matrix {target-entity: target-entity, requesting-node: tx-sender}))))

        ;; Access validation protocol
        (asserts! (validate-entity-presence target-entity) RESPONSE-ENTITY-NOT-FOUND)
        (asserts! (or 
                    (is-eq (get current-custodian entity-record) tx-sender)
                    (get permission-status node-authorization)
                  ) 
                RESPONSE-ACCESS-DENIED)

        ;; Duplicate membership verification
        (asserts! (is-none (map-get? collection-entity-registry {owner-node: tx-sender, collection-ref: collection-index, entity-ref: target-entity})) 
                 RESPONSE-ENTITY-DUPLICATE)

        (ok true)
    )
)

;; Constructs new dimensional cluster with initial entities
(define-public (construct-dimensional-cluster
        (cluster-designation (string-ascii 64))
        (cluster-synopsis (string-ascii 256))
        (thematic-classification (string-ascii 32))
        (founding-entities (list 20 uint))
        (cooperative-mode bool)
    )
    (let
        ((fresh-cluster-identifier (+ (var-get total-dimensional-clusters) u1))
         (verified-entities (filter validate-entity-presence founding-entities)))

        ;; Parameter validation protocol
        (asserts! (and (> (len cluster-designation) u0) (< (len cluster-designation) u65)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (and (> (len cluster-synopsis) u0) (< (len cluster-synopsis) u257)) RESPONSE-INVALID-IDENTIFIER)
        (asserts! (and (> (len thematic-classification) u0) (< (len thematic-classification) u33)) RESPONSE-INVALID-IDENTIFIER)

        ;; Architect registration in participation registry
        (map-insert cluster-participation-registry
            {cluster-ref: fresh-cluster-identifier, participant-node: tx-sender}
            {
                participation-active: true,
                entry-timestamp: block-height,
                architect-designation: true
            }
        )

        ;; Entity integration into cluster
        (map execute-cluster-entity-integration (map transform-entity-reference verified-entities))

        ;; Global cluster counter update
        (var-set total-dimensional-clusters fresh-cluster-identifier)

        (ok fresh-cluster-identifier)
    )
)

