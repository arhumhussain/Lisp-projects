(in-package #:medical-expert-system)

(defun run-inference (session &optional (kb *kb*))
  "Orchestrates rule matching, combines certainty factors, and constructs a diagnosis object.
Optionally tracks fired rules in the session object."
  (log-info "Starting inference run for patient: ~A" (patient-name (session-patient session)))
  (let* ((rules (kb-rules kb))
         ;; 1. Find all rules that match the current symptoms
         (matched-plists (match-rules session rules))
         ;; Extract rule structures to store in the session
         (fired-rules (mapcar (lambda (m) (getf m :rule)) matched-plists))
         ;; 2. Calculate combined certainty factors
         (scores-alist (calculate-scores matched-plists))
         ;; 3. Resolve disease IDs to disease instances, mapping candidates
         (matched-diseases nil))
    
    ;; Save the fired rules in the session for explanation logs
    (setf (session-active-rules session) fired-rules)

    (dolist (score scores-alist)
      (let* ((disease-id (car score))
             (cf (cdr score))
             (disease-inst (gethash disease-id (kb-diseases kb))))
        (when (and disease-inst (>= cf *default-certainty-threshold*))
          (push (cons disease-inst cf) matched-diseases))))

    ;; Keep descending sorted order
    (setq matched-diseases (nreverse matched-diseases))

    (log-info "Inference completed: ~A potential matches identified above threshold."
              (length matched-diseases))
    
    ;; 4. Construct and return final diagnosis report
    (make-diagnosis :patient (session-patient session)
                    :matched-diseases matched-diseases
                    :confidence-scores scores-alist)))
