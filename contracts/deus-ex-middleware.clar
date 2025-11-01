;; title: deus-ex-middleware
;; version: 1.0.0
;; summary: Minimal emergency save counters for users.
;; description: Users can deposit a quota of "saves" and later consume them to nullify a risky action (tracked off-chain by apps).

;; ------------------------------------
;; constants / errors
;; ------------------------------------
(define-constant ERR-NO-AMOUNT u200)
(define-constant ERR-NO-SAVES u201)

;; ------------------------------------
(define-constant EVENT-DEPOSIT "save-deposit")
(define-constant EVENT-CONSUME "save-consume")

;; ------------------------------------
;; storage
;; ------------------------------------
(define-map saves
  { owner: principal }
  { quota: uint,   ;; total deposited
    used: uint,    ;; total consumed
    updated-at: uint })

;; ------------------------------------
;; helpers
;; ------------------------------------
(define-private (get-saves? (who principal))
  (map-get? saves { owner: who })
)

(define-private (upsert-saves (who principal) (quota-delta uint) (use-delta uint))
  (let
    (
      (current (map-get? saves { owner: who }))
    )
    (if (is-some current)
      (let
        (
          (cur (unwrap! current (err u0)))
          (new-quota (+ (get quota cur) quota-delta))
          (new-used  (+ (get used cur) use-delta))
        )
        (begin
          (map-set saves { owner: who }
            { quota: new-quota,
              used: new-used,
              updated-at: (+ new-quota new-used) })
          (ok true)
        )
      )
      (begin
        (map-set saves { owner: who }
          { quota: quota-delta,
            used: use-delta,
            updated-at: (+ quota-delta use-delta) })
        (ok true)
      )
    )
  )
)

;; ------------------------------------
;; public functions
;; ------------------------------------
(define-public (deposit-saves (amount uint))
  (if (is-eq amount u0)
    (err ERR-NO-AMOUNT)
    (begin
      (unwrap! (upsert-saves tx-sender amount u0) (err u0))
      (print { event: EVENT-DEPOSIT, owner: tx-sender, amount: amount })
      (ok true)
    )
  )
)

(define-public (consume-save)
  (let
    (
      (current (get-saves? tx-sender))
    )
    (if (is-none current)
      (err ERR-NO-SAVES)
      (let
        (
          (row (unwrap! current (err u0)))
          (remaining (- (get quota row) (get used row)))
        )
        (if (is-eq remaining u0)
          (err ERR-NO-SAVES)
          (begin
            (unwrap! (upsert-saves tx-sender u0 u1) (err u0))
            (print { event: EVENT-CONSUME, owner: tx-sender })
            (ok true)
          )
        )
      )
    )
  )
)

;; ------------------------------------
;; read-only
;; ------------------------------------
(define-read-only (get-saves (who principal))
  (match (get-saves? who)
    data (ok data)
    (ok { quota: u0, used: u0, updated-at: u0 })
  )
)
