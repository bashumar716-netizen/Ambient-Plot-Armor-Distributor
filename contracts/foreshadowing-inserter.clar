;; title: foreshadowing-inserter
;; version: 1.0.0
;; summary: Plant and confirm lightweight "clues" about intended actions.
;; description: Users can register hints (topic + note), then later confirm them to build a verified track record.

;; ------------------------------------
;; constants / errors
;; ------------------------------------
(define-constant ERR-NOT-FOUND u100)
(define-constant ERR-NOT-OWNER u101)
(define-constant ERR-ALREADY-CONFIRMED u102)

;; ------------------------------------
;; storage
;; ------------------------------------
(define-data-var next-id uint u0)

(define-map clues
  { id: uint }
  { owner: principal,
    topic: (string-utf8 64),
    note: (string-utf8 160),
    created-at: uint,
    confirmed: bool })

;; ------------------------------------
;; events (printed tuples)
;; ------------------------------------
(define-constant EVENT-ADD "clue-add")
(define-constant EVENT-CONFIRM "clue-confirm")

;; ------------------------------------
;; helpers
;; ------------------------------------
(define-private (is-sender (p principal))
  (is-eq tx-sender p)
)

(define-private (exists-clue (id uint))
  (is-some (map-get? clues { id: id }))
)

(define-private (get-clue-or-err (id uint))
  (match (map-get? clues { id: id })
    clue (ok clue)
    (err ERR-NOT-FOUND)
  )
)

(define-private (print-add (id uint) (owner principal) (topic (string-utf8 64)))
  (print { event: EVENT-ADD, id: id, owner: owner, topic: topic })
)

(define-private (print-confirm (id uint) (owner principal))
  (print { event: EVENT-CONFIRM, id: id, owner: owner })
)

;; ------------------------------------
;; public functions
;; ------------------------------------
;; Add a new clue. Returns its id.
(define-public (add-clue (topic (string-utf8 64)) (note (string-utf8 160)))
  (begin
    (let
      (
        (id (+ u1 (var-get next-id)))
      )
      (var-set next-id id)
      (map-set clues { id: id }
        { owner: tx-sender,
          topic: topic,
          note: note,
          created-at: id,
          confirmed: false })
      (print-add id tx-sender topic)
      (ok id)
    )
  )
)

;; Confirm an existing clue. Returns ok(true) on success.
(define-public (confirm-clue (id uint))
  (match (get-clue-or-err id)
    clue
      (if (not (is-sender (get owner clue)))
        (err ERR-NOT-OWNER)
        (if (is-eq (get confirmed clue) true)
          (err ERR-ALREADY-CONFIRMED)
          (begin
            (map-set clues { id: id }
              { owner: (get owner clue),
                topic: (get topic clue),
                note: (get note clue),
                created-at: (get created-at clue),
                confirmed: true })
            (print-confirm id (get owner clue))
            (ok true)
          )
        )
      )
    err-code (err err-code)
  )
)

;; ------------------------------------
;; read-only functions
;; ------------------------------------
(define-read-only (get-clue (id uint))
  (match (map-get? clues { id: id })
    clue (ok clue)
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-next-id)
  (var-get next-id)
)
