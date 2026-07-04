(in-package #:medical-expert-system)

(defun validate-string (input field-name)
  "Ensures input is a non-empty string."
  (if (or (not (stringp input)) (string-empty-p input))
      (error 'validation-error :message (format nil "Field '~A' must be a non-empty string." field-name))
      (trim-whitespace input)))

(defun validate-integer (input field-name)
  "Validates and parses input into an integer."
  (cond
    ((integerp input) input)
    ((stringp input)
     (handler-case
         (parse-integer input :junk-allowed nil)
       (error ()
         (error 'validation-error :message (format nil "Field '~A' must be a valid integer." field-name)))))
    (t (error 'validation-error :message (format nil "Field '~A' is not a valid integer type." field-name)))))

(defun validate-float (input field-name)
  "Validates and parses input into a float."
  (cond
    ((floatp input) input)
    ((integerp input) (coerce input 'float))
    ((stringp input)
     (handler-case
         (let ((parsed (read-from-string input nil nil)))
           (if (numberp parsed)
               (coerce parsed 'float)
               (error 'validation-error :message (format nil "Field '~A' must be a valid number." field-name))))
       (error ()
         (error 'validation-error :message (format nil "Field '~A' must be a valid number." field-name)))))
    (t (error 'validation-error :message (format nil "Field '~A' is not a valid numeric type." field-name)))))

(defun validate-range (value min max field-name)
  "Validates that value falls within min and max constraints."
  (if (or (< value min) (> value max))
      (error 'validation-error :message (format nil "Field '~A' value (~A) must be between ~A and ~A." field-name value min max))
      value))
