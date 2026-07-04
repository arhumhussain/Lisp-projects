(in-package #:medical-expert-system)

(defun prompt-read-string (prompt)
  "Prompts the user and reads a string, looping until valid."
  (loop
     (format t "~A: " prompt)
     (force-output)
     (let ((input (trim-whitespace (read-line))))
       (handler-case
           (return (validate-string input prompt))
         (validation-error (c)
           (print-alert (error-message c) :type :error))))))

(defun prompt-read-string-optional (prompt)
  "Prompts the user and reads a string, returning empty string if they just press Enter."
  (format t "~A: " prompt)
  (force-output)
  (trim-whitespace (read-line)))

(defun prompt-read-integer (prompt)
  "Prompts the user and reads an integer, looping until valid."
  (loop
     (format t "~A: " prompt)
     (force-output)
     (let ((input (trim-whitespace (read-line))))
       (handler-case
           (return (validate-integer input prompt))
         (validation-error (c)
           (print-alert (error-message c) :type :error))))))

(defun prompt-read-range (prompt min max)
  "Prompts user for integer input falling within range constraints."
  (loop
     (let ((val (prompt-read-integer (format nil "~A (~A-~A)" prompt min max))))
       (handler-case
           (return (validate-range val min max prompt))
         (validation-error (c)
           (print-alert (error-message c) :type :error))))))

(defun prompt-read-choice (prompt choices)
  "Prompts user to select from list of string choices. Returns the zero-indexed integer selection."
  (format t "~A~%" prompt)
  (loop for idx from 0 for c in choices do
       (format t "  [~A] ~A~%" (1+ idx) c))
  (let ((choice-num (prompt-read-range "Select an option" 1 (length choices))))
    (1- choice-num)))
