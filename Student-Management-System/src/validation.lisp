(in-package :student-system.validation)

;;; ============================================================================
;;; Domain Validation Layer
;;; ============================================================================

(defun valid-name-p (name)
  "Checks if name is a valid student name (non-empty string).

   Function Name: valid-name-p
   Purpose: Validate name field.
   Inputs:
     - name: Value to check.
   Outputs:
     - T if valid, NIL otherwise."
  (and (stringp name)
       (not (student-system.utils:string-empty-p name))))

(defun valid-age-p (age)
  "Checks if age is a valid student age (integer between 15 and 100).

   Function Name: valid-age-p
   Purpose: Validate student age bounds.
   Inputs:
     - age: Value to check.
   Outputs:
     - T if valid, NIL otherwise."
  (and (integerp age)
       (>= age 15)
       (<= age 100)))

(defun valid-semester-p (semester)
  "Checks if semester is valid (integer between 1 and 10).

   Function Name: valid-semester-p
   Purpose: Validate semester range.
   Inputs:
     - semester: Value to check.
   Outputs:
     - T if valid, NIL otherwise."
  (and (integerp semester)
       (>= semester 1)
       (<= semester 10)))

(defun valid-cgpa-p (cgpa)
  "Checks if CGPA is a valid decimal between 0.0 and 4.0.

   Function Name: valid-cgpa-p
   Purpose: Validate student CGPA range.
   Inputs:
     - cgpa: Value to check.
   Outputs:
     - T if valid, NIL otherwise."
  (and (numberp cgpa)
       (>= cgpa 0.0)
       (<= cgpa 4.0)))

(defun valid-email-p (email)
  "Checks if email is a valid email format without using regex.
   Requires:
     - Single '@' symbol.
     - At least one character before the '@'.
     - At least one '.' after the '@'.
     - At least one character between '@' and '.'.
     - At least one character after the '.'.

   Function Name: valid-email-p
   Purpose: Validate email structure.
   Inputs:
     - email: Value to check.
   Outputs:
     - T if valid email format, NIL otherwise."
  (and (stringp email)
       (let ((at-pos (position #\@ email)))
         (and at-pos
              (> at-pos 0)                      ; Character before '@'
              (< at-pos (1- (length email)))     ; Character after '@'
              (= (count #\@ email) 1)           ; Exactly one '@'
              (let ((dot-pos (position #\. email :start (1+ at-pos))))
                (and dot-pos
                     (> dot-pos (1+ at-pos))    ; Character between '@' and '.'
                     (< dot-pos (1- (length email))))))))) ; Character after '.'
