(in-package #:medical-expert-system-tests)

(deftest test-string-validation ()
  (assert (string= (med-system:validate-string "  hello  " "Test String") "hello"))
  (handler-case
      (progn
        (med-system:validate-string "" "Empty String")
        (error "Failed validation-error trigger"))
    (med-system:validation-error (c)
      (declare (ignore c))
      t)))

(deftest test-range-validation ()
  (assert (= (med-system:validate-range 5 1 10 "Test Range") 5))
  (handler-case
      (progn
        (med-system:validate-range 15 1 10 "Range Overflow")
        (error "Failed range constraint"))
    (med-system:validation-error (c)
      (declare (ignore c))
      t)))

(deftest test-integer-validation ()
  (assert (= (med-system:validate-integer "123" "Integer Parsing") 123))
  (handler-case
      (progn
        (med-system:validate-integer "abc" "Invalid Integer")
        (error "Failed invalid integer filter"))
    (med-system:validation-error (c)
      (declare (ignore c))
      t)))
