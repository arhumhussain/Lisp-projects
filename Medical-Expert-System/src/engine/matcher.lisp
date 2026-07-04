(in-package #:medical-expert-system)

(defun get-session-symptom-severity (session symptom-id)
  "Looks up the severity of symptom-id reported in the session. Returns nil if not reported."
  (let ((found (find symptom-id (session-symptoms session) :key #'symptom-id :test #'string=)))
    (when found
      (symptom-severity found))))

(defun evaluate-premise (premise session)
  "Recursively evaluates a logical premise expression against the session symptoms.
Premise forms:
- (:symptom \"ID\" [:min severity-val])
- (and form1 form2 ...)
- (or form1 form2 ...)
- (not form)"
  (cond
    ((null premise) t)
    ((eq (car premise) :symptom)
     (let* ((sym-id (second premise))
            (min-sev (getf (cddr premise) :min 1))
            (actual-sev (get-session-symptom-severity session sym-id)))
       (if (and actual-sev (>= actual-sev min-sev))
           ;; Return the fraction of actual severity over max severity as the 'symptom match certainty'
           (/ (float actual-sev) (float +max-severity+))
           nil)))
    ((eq (car premise) 'and)
     (let ((results (mapcar (lambda (sub) (evaluate-premise sub session)) (cdr premise))))
       (if (member nil results)
           nil
           ;; In fuzzy logic/CF logic, AND is the minimum of sub-certainties
           (reduce #'min results))))
    ((eq (car premise) 'or)
     (let* ((results (remove nil (mapcar (lambda (sub) (evaluate-premise sub session)) (cdr premise)))))
       (if (null results)
           nil
           ;; In fuzzy logic/CF logic, OR is the maximum of sub-certainties
           (reduce #'max results))))
    ((eq (car premise) 'not)
     (let ((result (evaluate-premise (second premise) session)))
       (if (null result)
           1.0
           (max 0.0 (- 1.0 (float result))))))
    (t (error 'inference-error :message (format nil "Invalid premise operator: ~A" (car premise))))))

(defun match-rules (session rules)
  "Iterates through rules and returns a list of plist results containing (:rule rule :match-certainty value) for matching rules."
  (let ((matched nil))
    (dolist (r rules)
      (let ((cert (evaluate-premise (rule-premise r) session)))
        (when cert
          (push (list :rule r :match-certainty cert) matched))))
    (nreverse matched)))
