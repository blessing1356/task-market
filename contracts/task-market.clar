;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;  task-market.clar
;;  A decentralized job/task marketplace on the Stacks blockchain
;;  -------------------------------------------------------------
;;  - Users post tasks with STX bounties.
;;  - Others claim unassigned tasks.
;;  - Assigned workers complete the work to receive payment.
;;
;;  Author: GPT-5 Example Repository
;;  Version: 1.0
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; DATA DEFINITIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Keeps track of the total number of tasks created.
(define-data-var task-count uint u0)

;; Primary storage map for all tasks.
(define-map tasks
  {id: uint}
  {creator: principal, worker: (optional principal), bounty: uint, desc: (string-utf8 200), done: bool}
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; ERROR CODES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-CLAIMED (err u409))
(define-constant ERR-NO-WORKER (err u401))
(define-constant ERR-NOT-WORKER (err u403))
(define-constant ERR-TRANSFER-FAILED (err u501))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PUBLIC FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;--------------------------------------------------------------
;; post-task
;;--------------------------------------------------------------
;; A user posts a new task with a bounty and description.
;; The bounty is transferred to the contract as escrow.
;;
;; @param desc   - short description of the task
;; @param bounty - bounty amount in micro-STX
;; @return (ok id) - new task ID
;;--------------------------------------------------------------

(define-public (post-task (desc (string-utf8 200)) (bounty uint))
  (let ((id (+ (var-get task-count) u1)))
    ;; Transfer the bounty into contract escrow
    (try! (stx-transfer? bounty tx-sender (as-contract tx-sender)))
    ;; Store task details
    (map-set tasks
      { id: id }
      {
        creator: tx-sender,
        worker: none,
        bounty: bounty,
        desc: desc,
        done: false
      }
    )
    ;; Increment counter
    (var-set task-count id)
    (ok id)
  )
)

;;--------------------------------------------------------------
;; claim-task
;;--------------------------------------------------------------
;; A worker claims an available task.
;; Each task can only be claimed once.
;;
;; @param id - task ID
;; @return "claimed"
;;--------------------------------------------------------------

(define-public (claim-task (id uint))
  (match (map-get? tasks { id: id })
    data
    (begin
      ;; Ensure the task is not already claimed
      (asserts! (is-eq (get worker data) none) ERR-ALREADY-CLAIMED)
      ;; Update the task with the worker
      (map-set tasks
        { id: id }
        {
          creator: (get creator data),
          worker: (some tx-sender),
          bounty: (get bounty data),
          desc: (get desc data),
          done: false
        }
      )
      (ok "claimed")
    )
    ERR-NOT-FOUND
  )
)

;;--------------------------------------------------------------
;; complete-task
;;--------------------------------------------------------------
;; The assigned worker completes the task and receives payment.
;;
;; @param id - task ID
;; @return "task completed"
;;--------------------------------------------------------------

(define-public (complete-task (id uint))
  (match (map-get? tasks { id: id })
    data
    (begin
      ;; Ensure a worker is assigned
      (asserts! (is-some (get worker data)) ERR-NO-WORKER)
      ;; Only the assigned worker can complete
      (asserts! (is-eq (some tx-sender) (get worker data)) ERR-NOT-WORKER)
      ;; Mark task done
      (map-set tasks
        { id: id }
        {
          creator: (get creator data),
          worker: (get worker data),
          bounty: (get bounty data),
          desc: (get desc data),
          done: true
        }
      )
      ;; Pay the worker from escrow
      (try! (stx-transfer? (get bounty data)
                           (as-contract tx-sender)
                           (unwrap-panic (get worker data))))
      (ok "task completed")
    )
    ERR-NOT-FOUND
  )
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; READ-ONLY FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;--------------------------------------------------------------
;; get-task
;;--------------------------------------------------------------
;; Returns a task record if it exists.
;;
;; @param id - task ID
;; @return optional {creator, worker, bounty, desc, done}
;;--------------------------------------------------------------

(define-read-only (get-task (id uint))
  (map-get? tasks { id: id })
)

;;--------------------------------------------------------------
;; get-task-count
;;--------------------------------------------------------------
;; Returns the current number of tasks created.
;;
;; @return uint
;;--------------------------------------------------------------

(define-read-only (get-task-count)
  (var-get task-count)
)

;;--------------------------------------------------------------
;; list-open-tasks
;;--------------------------------------------------------------
;; Returns a list of all task IDs that are not yet claimed or done.
;; (Note: for demo only, since Clarity does not support dynamic iteration)
;;--------------------------------------------------------------
;; For real apps, you had query this via off-chain indexers like
;; Stacks API or Clarinet chain state tools.

;; placeholder read-only (demo)
(define-read-only (contract-info)
  {
    total-tasks: (var-get task-count),
    contract-balance: (stx-get-balance (as-contract tx-sender))
  }
)


