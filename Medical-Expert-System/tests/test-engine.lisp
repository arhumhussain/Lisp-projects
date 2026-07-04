(in-package #:cl-user)
(defpackage #:medical-expert-system-tests
  (:use #:cl #:medical-expert-system)
  (:export #:run-all-tests))
(in-package #:medical-expert-system-tests)

(defmacro deftest (name &body body)
  "Defines a simple unit test assertion function."
  `(defun ,name ()
     (format t "Running test: ~A... " ',name)
     (handler-case
         (progn
           ,@body
           (format t "PASSED~%"))
       (error (c)
         (format t "FAILED (~A)~%" c)
         nil))))

(defun approx-equal (a b &optional (epsilon 0.0001))
  (< (abs (- a b)) epsilon))

;; 1. Certainty Combining Formula tests
(deftest test-combine-cf-both-positive ()
  (assert (approx-equal (med-system::combine-cf 0.6 0.4) 0.76))
  (assert (approx-equal (med-system::combine-cf 0.8 0.5) 0.90)))

(deftest test-combine-cf-both-negative ()
  (assert (approx-equal (med-system::combine-cf -0.6 -0.4) -0.76)))

(deftest test-combine-cf-mixed-signs ()
  (assert (approx-equal (med-system::combine-cf 0.6 -0.4) 0.3333333)))

