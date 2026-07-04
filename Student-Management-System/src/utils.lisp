(in-package :student-system.utils)

;;; ============================================================================
;;; Helper Utilities File
;;; ============================================================================

(defun string-trim-whitespace (str)
  "Trims spaces, tabs, newlines, and carriage returns from both ends of a string.
   
   Function Name: string-trim-whitespace
   Purpose: Clean user input by removing extra trailing/leading whitespace.
   Inputs:
     - str: A string to trim.
   Outputs:
     - A new string with whitespace removed from ends."
  (string-trim '(#\Space #\Tab #\Newline #\Return) str))

(defun string-empty-p (str)
  "Checks if a string is empty or contains only whitespace.

   Function Name: string-empty-p
   Purpose: Detect blank input.
   Inputs:
     - str: A string to check.
   Outputs:
     - T if the string is empty or only whitespace, NIL otherwise."
  (string= "" (string-trim-whitespace str)))

(defun prompt-read (prompt-string)
  "Prompts the user with prompt-string and reads a line of text.

   Function Name: prompt-read
   Purpose: Basic user prompt interface.
   Inputs:
     - prompt-string: The prompt to display.
   Outputs:
     - A string containing the user's input, with leading/trailing whitespace trimmed."
  (format t "~A" prompt-string)
  (finish-output)
  (string-trim-whitespace (read-line)))

(defun safe-parse-integer (str)
  "Safely parse an integer from a string without raising errors or executing code.

   Function Name: safe-parse-integer
   Purpose: Safe numeric parsing from raw input.
   Inputs:
     - str: String to parse.
   Outputs:
     - An integer if successful, or NIL if parsing fails."
  (handler-case
      (multiple-value-bind (val pos)
          (parse-integer str :junk-allowed t)
        (if (and val (= pos (length str)))
            val
            nil))
    (error () nil)))

(defun safe-parse-float (str)
  "Safely parse a float from a string without raising errors or executing code.

   Function Name: safe-parse-float
   Purpose: Safe floating-point parsing.
   Inputs:
     - str: String to parse.
   Outputs:
     - A float if successful, or NIL if parsing fails."
  (let ((*read-eval* nil))
    (handler-case
        (let ((val (read-from-string str)))
          (if (numberp val)
              (coerce val 'float)
              nil))
      (error () nil))))

(defun prompt-read-number (prompt-string &key min max)
  "Repeatedly prompts the user until a valid integer is entered within bounds.

   Function Name: prompt-read-number
   Purpose: Fetch a valid bound integer from CLI.
   Inputs:
     - prompt-string: The prompt to display.
     - min (optional): The minimum allowed value (inclusive).
     - max (optional): The maximum allowed value (inclusive).
   Outputs:
     - A valid integer satisfying the bounds."
  (loop
     (let* ((input (prompt-read prompt-string))
            (val (safe-parse-integer input)))
       (cond
         ((null val)
          (format t "Error: Please enter a valid integer.~%"))
         ((and min (< val min))
          (format t "Error: Value must be at least ~A.~%" min))
         ((and max (> val max))
          (format t "Error: Value must be at most ~A.~%" max))
         (t (return val))))))

(defun prompt-read-float (prompt-string &key min max)
  "Repeatedly prompts the user until a valid float is entered within bounds.

   Function Name: prompt-read-float
   Purpose: Fetch a valid bound float from CLI.
   Inputs:
     - prompt-string: The prompt to display.
     - min (optional): The minimum allowed value (inclusive).
     - max (optional): The maximum allowed value (inclusive).
   Outputs:
     - A valid float satisfying the bounds."
  (loop
     (let* ((input (prompt-read prompt-string))
            (val (safe-parse-float input)))
       (cond
         ((null val)
          (format t "Error: Please enter a valid decimal number.~%"))
         ((and min (< val min))
          (format t "Error: Value must be at least ~A.~%" min))
         ((and max (> val max))
          (format t "Error: Value must be at most ~A.~%" max))
         (t (return val))))))
