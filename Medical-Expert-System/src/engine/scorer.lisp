(in-package #:medical-expert-system)

(defun combine-cf (cf1 cf2)
  "Combines two certainty factors using classic MYCIN combining formula."
  (cond
    ;; Both positive
    ((and (>= cf1 0.0) (>= cf2 0.0))
     (+ cf1 (* cf2 (- 1.0 cf1))))
    ;; Both negative
    ((and (< cf1 0.0) (< cf2 0.0))
     (+ cf1 (* cf2 (+ 1.0 cf1))))
    ;; Opposite signs
    (t
     (/ (+ cf1 cf2)
        (- 1.0 (min (abs cf1) (abs cf2)))))))

(defun calculate-scores (matched-plists)
  "Aggregates rules concluding same disease IDs.
matched-plists is a list of (:rule rule :match-certainty cert).
Returns an alist mapping disease-id to combined certainty factor."
  (let ((scores (make-hash-table :test 'equal)))
    (dolist (m matched-plists)
      (let* ((r (getf m :rule))
             (match-cert (getf m :match-certainty))
             (disease-id (rule-conclusion r))
             ;; Rule conclusion certainty = rule certainty * match certainty
             (concluded-cf (* (rule-cf r) (float match-cert)))
             (existing-cf (gethash disease-id scores)))
        (setf (gethash disease-id scores)
              (if existing-cf
                  (combine-cf existing-cf concluded-cf)
                  concluded-cf))))
    (let ((results nil))
      (maphash (lambda (k v)
                 (push (cons k v) results))
               scores)
      ;; Sort descending by certainty
      (sort results #'> :key #'cdr))))
