(in-package #:medical-expert-system-tests)

(deftest test-ui-utils-formatting ()
  ;; Test that print-horizontal-rule outputs without errors
  (let ((output (with-output-to-string (stream)
                  (let ((*standard-output* stream))
                    (med-system::print-horizontal-rule #\- 10)))))
    (assert (string= output (format nil "----------~%"))))
  
  (let ((output (with-output-to-string (stream)
                  (let ((*standard-output* stream))
                    (med-system::print-alert "Alert test" :type :info)))))
    (assert (string= output (format nil "[INFO] Alert test~%")))))

;; Master test runner
(defun run-all-tests ()
  "Executes all registered unit test suites."
  (format t "=== Running Medical Expert System Tests ===~%")
  (test-combine-cf-both-positive)
  (test-combine-cf-both-negative)
  (test-combine-cf-mixed-signs)
  (test-rule-matching)
  (test-string-validation)
  (test-range-validation)
  (test-integer-validation)
  (test-ui-utils-formatting)
  (format t "==========================================~%")
  t)
