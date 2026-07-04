(in-package :student-system.menu)

;;; ============================================================================
;;; Presentation Layer - CLI Menu Loop and workflows
;;; ============================================================================

(defvar *unsaved-changes* nil
  "Flag indicating if there are unsaved changes in the session.")

(defvar *db-filepath* "data/students.db"
  "Default file path for database persistence.")

;;; ============================================================================
;;; Formatting & Table Printing Helpers
;;; ============================================================================

(defun truncate-string (str max-len)
  "Truncates a string to max-len, appending '...' if truncated.

   Function Name: truncate-string
   Purpose: Prevent table overflow.
   Inputs:
     - str: String to truncate.
     - max-len: Maximum length allowed.
   Outputs: Truncated string."
  (if (> (length str) max-len)
      (concatenate 'string (subseq str 0 (- max-len 3)) "...")
      str))

(defun print-students-table (students)
  "Prints a list of student records in a beautiful ASCII table using format directives.

   Function Name: print-students-table
   Purpose: Display students in a clean grid.
   Inputs:
     - students: List of student CLOS objects.
   Outputs: Prints to standard output, returns NIL."
  (if (null students)
      (format t "~%[No student records found]~%~%")
      (progn
        ;; Print top border
        ;; Repeatedly pads empty strings with hyphens using ~v,,,'-A to achieve the desired width.
        (format t "~%+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+~%"
                6 "" 20 "" 5 "" 15 "" 8 "" 6 "" 25 "")
        ;; Header row
        (format t "| ~6A | ~20A | ~5A | ~15A | ~8A | ~6A | ~25A |~%"
                "ID" "Name" "Age" "Dept" "Semester" "CGPA" "Email")
        ;; Header separator border
        (format t "+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+~%"
                6 "" 20 "" 5 "" 15 "" 8 "" 6 "" 25 "")
        ;; Data rows
        (dolist (s students)
          (format t "| ~6D | ~20A | ~5D | ~15A | ~8D | ~6,2F | ~25A |~%"
                  (student-system.student:student-id s)
                  (truncate-string (student-system.student:student-name s) 20)
                  (student-system.student:student-age s)
                  (truncate-string (student-system.student:student-department s) 15)
                  (student-system.student:student-semester s)
                  (student-system.student:student-cgpa s)
                  (truncate-string (student-system.student:student-email s) 25)))
        ;; Bottom border
        (format t "+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+-~v,,,'-A-+~%~%"
                6 "" 20 "" 5 "" 15 "" 8 "" 6 "" 25 ""))))

;;; ============================================================================
;;; User Prompts with High-Order Validation Logic
;;; ============================================================================

(defun prompt-validated-string (prompt-str validation-fn error-msg)
  "Prompts for input and continuously loops until validation-fn returns true.

   Function Name: prompt-validated-string
   Purpose: Read and validate a string.
   Inputs:
     - prompt-str: Prompt message.
     - validation-fn: Predicate function.
     - error-msg: Warning printed on failure.
   Outputs: Valid string."
  (loop
     (let ((input (student-system.utils:prompt-read prompt-str)))
       (if (funcall validation-fn input)
           (return input)
           (format t "Error: ~A~%" error-msg)))))

(defun prompt-validated-number (prompt-str validation-fn error-msg &key is-float min max)
  "Prompts for numerical input, parses it safely, and validates bounds.

   Function Name: prompt-validated-number
   Purpose: Read and validate an integer or float.
   Inputs:
     - prompt-str: Prompt message.
     - validation-fn: Predicate function.
     - error-msg: Warning printed on failure.
     - is-float: T to parse as float, NIL for integer.
     - min / max: Bound options.
   Outputs: Valid number."
  (loop
     (let* ((input (student-system.utils:prompt-read prompt-str))
            (val (if is-float
                     (student-system.utils::safe-parse-float input)
                     (student-system.utils::safe-parse-integer input))))
       (cond
         ((null val)
          (format t "Error: Please enter a valid decimal number.~%"))
         ((and min (< val min))
          (format t "Error: Value must be at least ~A.~%" min))
         ((and max (> val max))
          (format t "Error: Value must be at most ~A.~%" max))
         ((funcall validation-fn val)
          (return val))
         (t
          (format t "Error: ~A~%" error-msg))))))

;;; ============================================================================
;;; Menu Workflows
;;; ============================================================================

(defun add-student-workflow ()
  "Prompts the user step-by-step to input details of a new student record.

   Function Name: add-student-workflow
   Purpose: Handle the 'Add Student' UI path.
   Inputs: None
   Outputs: NIL"
  (format t "~%--- Add New Student ---~%")
  (let ((id (loop
               (let ((parsed-id (student-system.utils:prompt-read-number "Enter Student ID (Positive Integer): " :min 1)))
                 (if (student-system.database:search-student-by-id parsed-id)
                     (format t "Error: A student with ID ~A already exists.~%" parsed-id)
                     (return parsed-id)))))
        (name (prompt-validated-string "Enter Student Name: "
                                       #'student-system.validation:valid-name-p
                                       "Name cannot be empty."))
        (age (prompt-validated-number "Enter Student Age (15-100): "
                                      #'student-system.validation:valid-age-p
                                      "Age must be an integer between 15 and 100."
                                      :min 15 :max 100))
        (department (prompt-validated-string "Enter Department: "
                                             (lambda (str) (not (student-system.utils:string-empty-p str)))
                                             "Department cannot be empty."))
        (semester (prompt-validated-number "Enter Semester (1-10): "
                                           #'student-system.validation:valid-semester-p
                                           "Semester must be an integer between 1 and 10."
                                           :min 1 :max 10))
        (cgpa (prompt-validated-number "Enter CGPA (0.0-4.0): "
                                       #'student-system.validation:valid-cgpa-p
                                       "CGPA must be a decimal between 0.0 and 4.0."
                                       :is-float t :min 0.0 :max 4.0))
        (email (prompt-validated-string "Enter Email Address: "
                                        #'student-system.validation:valid-email-p
                                        "Please enter a valid email address structure.")))
    (let ((student (student-system.student:make-student
                    :id id :name name :age age :department department
                    :semester semester :cgpa cgpa :email email)))
      (student-system.database:add-student student)
      (format t "~%Success: Student '~A' (ID: ~D) added successfully!~%" name id)
      (setf *unsaved-changes* t))))

(defun delete-student-workflow ()
  "Prompts the user for a student ID, shows details, and deletes it after confirmation.

   Function Name: delete-student-workflow
   Purpose: Handle the 'Delete Student' UI path.
   Inputs: None
   Outputs: NIL"
  (format t "~%--- Delete Student Record ---~%")
  (let* ((id (student-system.utils:prompt-read-number "Enter Student ID to delete: " :min 1))
         (student (student-system.database:search-student-by-id id)))
    (if (null student)
        (format t "Error: Student with ID ~A not found.~%" id)
        (progn
          (format t "~%About to delete student:~%")
          (student-system.student:print-student-details student)
          (let ((confirm (student-system.utils:prompt-read "Are you sure you want to delete this student? (yes/no): ")))
            (if (string-equal confirm "yes")
                (progn
                  (student-system.database:delete-student id)
                  (format t "~%Success: Student record deleted!~%")
                  (setf *unsaved-changes* t))
                (format t "~%Deletion cancelled.~%")))))))

(defun update-student-workflow ()
  "Queries for an ID and prompts for field updates, allowing defaults by pressing [Enter].

   Function Name: update-student-workflow
   Purpose: Handle the 'Update Student' UI path.
   Inputs: None
   Outputs: NIL"
  (format t "~%--- Update Student Record ---~%")
  (let* ((id (student-system.utils:prompt-read-number "Enter Student ID to update: " :min 1))
         (student (student-system.database:search-student-by-id id)))
    (if (null student)
        (format t "Error: Student with ID ~A not found.~%" id)
        (progn
          (format t "~%Updating record for ~A (ID ~A).~%" (student-system.student:student-name student) id)
          (format t "Press [Enter] on any field to keep its current value.~%~%")
          
          (let ((name (let ((input (student-system.utils:prompt-read (format nil "Name [~A]: " (student-system.student:student-name student)))))
                        (cond
                          ((student-system.utils:string-empty-p input) nil)
                          ((student-system.validation:valid-name-p input) input)
                          (t (format t "Warning: Invalid name. Keeping original.~%") nil))))
                (age (let ((input (student-system.utils:prompt-read (format nil "Age [~D]: " (student-system.student:student-age student)))))
                       (if (student-system.utils:string-empty-p input)
                           nil
                           (let ((val (student-system.utils::safe-parse-integer input)))
                             (if (and val (student-system.validation:valid-age-p val))
                                 val
                                 (progn (format t "Warning: Invalid age (15-100). Keeping original.~%") nil))))))
                (department (let ((input (student-system.utils:prompt-read (format nil "Department [~A]: " (student-system.student:student-department student)))))
                              (if (student-system.utils:string-empty-p input) nil input)))
                (semester (let ((input (student-system.utils:prompt-read (format nil "Semester [~D]: " (student-system.student:student-semester student)))))
                            (if (student-system.utils:string-empty-p input)
                                nil
                                (let ((val (student-system.utils::safe-parse-integer input)))
                                  (if (and val (student-system.validation:valid-semester-p val))
                                      val
                                      (progn (format t "Warning: Invalid semester (1-10). Keeping original.~%") nil))))))
                (cgpa (let ((input (student-system.utils:prompt-read (format nil "CGPA [~,2F]: " (student-system.student:student-cgpa student)))))
                        (if (student-system.utils:string-empty-p input)
                            nil
                            (let ((val (student-system.utils::safe-parse-float input)))
                              (if (and val (student-system.validation:valid-cgpa-p val))
                                  val
                                  (progn (format t "Warning: Invalid CGPA (0.0-4.0). Keeping original.~%") nil))))))
                (email (let ((input (student-system.utils:prompt-read (format nil "Email [~A]: " (student-system.student:student-email student)))))
                         (if (student-system.utils:string-empty-p input)
                             nil
                             (if (student-system.validation:valid-email-p input)
                                 input
                                 (progn (format t "Warning: Invalid email format. Keeping original.~%") nil))))))
            
            (student-system.database:update-student id
                                                     :name name
                                                     :age age
                                                     :department department
                                                     :semester semester
                                                     :cgpa cgpa
                                                     :email email)
            (format t "~%Success: Student record updated!~%")
            (setf *unsaved-changes* t))))))

(defun search-student-workflow ()
  "Provides choices to search a student by ID or by name query.

   Function Name: search-student-workflow
   Purpose: Handle the 'Search Student' UI path.
   Inputs: None
   Outputs: NIL"
  (format t "~%--- Search Students ---~%")
  (format t "1. Search by Student ID~%")
  (format t "2. Search by Name Substring~%")
  (let ((choice (student-system.utils:prompt-read-number "Enter choice (1-2): " :min 1 :max 2)))
    (cond
      ((= choice 1)
       (let* ((id (student-system.utils:prompt-read-number "Enter Student ID: " :min 1))
              (student (student-system.database:search-student-by-id id)))
         (if student
             (progn
               (format t "~%Match Found:~%")
               (student-system.student:print-student-details student))
             (format t "~%No student found with ID ~D.~%" id))))
      ((= choice 2)
       (let* ((query (student-system.utils:prompt-read "Enter Name Substring: "))
              (results (student-system.database:search-students-by-name query)))
         (if results
             (progn
               (format t "~%~D matching student(s) found:~%" (length results))
               (print-students-table results))
             (format t "~%No matching students found for query ~S.~%" query)))))))

(defun list-students-workflow ()
  "Lists all students in tabular form and opens a sub-menu for sorting, filtering, or aggregations.

   Function Name: list-students-workflow
   Purpose: Handle listing, sorting, and reporting.
   Inputs: None
   Outputs: NIL"
  (let ((current-list (student-system.database:list-all-students)))
    (print-students-table current-list)
    (loop
       (format t "List Options:~%")
       (format t "1. Back to Main Menu~%")
       (format t "2. Sort Students~%")
       (format t "3. Filter Students~%")
       (format t "4. Calculate Average CGPA~%")
       (let ((choice (student-system.utils:prompt-read-number "Choose option (1-4): " :min 1 :max 4)))
         (cond
           ((= choice 1) (return))
           ((= choice 2)
            (format t "~%Sort fields: 1. ID, 2. Name, 3. Age, 4. CGPA~%")
            (let* ((field-choice (student-system.utils:prompt-read-number "Sort field (1-4): " :min 1 :max 4))
                   (order-choice (student-system.utils:prompt-read "Sort order (asc/desc): "))
                   (field (ecase field-choice
                            (1 :id)
                            (2 :name)
                            (3 :age)
                            (4 :cgpa)))
                   (asc (not (string-equal order-choice "desc")))
                   (sorted (student-system.database:sort-students-by field :ascending asc)))
              (print-students-table sorted)))
           ((= choice 3)
            (format t "~%Filter fields: 1. Department, 2. Semester~%")
            (let* ((field-choice (student-system.utils:prompt-read-number "Filter field (1-2): " :min 1 :max 2)))
              (cond
                ((= field-choice 1)
                 (let* ((dept (student-system.utils:prompt-read "Enter Department name: "))
                        (filtered (student-system.database:filter-students-by :department dept)))
                   (print-students-table filtered)))
                ((= field-choice 2)
                 (let* ((sem (student-system.utils:prompt-read-number "Enter Semester (1-10): " :min 1 :max 10))
                        (filtered (student-system.database:filter-students-by :semester sem)))
                   (print-students-table filtered))))))
           ((= choice 4)
            (let ((avg (student-system.database:calculate-average-cgpa)))
              (format t "~%Average CGPA of all students: ~,2F~%~%" avg))))))))

;;; ============================================================================
;;; Core Interactive Menu Loop
;;; ============================================================================

(defun run-menu-loop (&key (db-path *db-filepath*))
  "Loads the database file and manages the interactive CLI terminal.

   Function Name: run-menu-loop
   Purpose: Main UI interactive driver.
   Inputs:
     - db-path (optional): Override data filepath.
   Outputs: Runs terminal loop, prints exit signals."
  (student-system.logger:log-event :info "Interactive menu loop started. Database path: ~A" db-path)
  (setf *db-filepath* db-path)
  ;; Ensure parent directory exists (e.g. data/)
  (ensure-directories-exist *db-filepath*)
  ;; Attempt loading S-expression file
  (let ((load-result (student-system.file:load-database-from-file *db-filepath*)))
    (when load-result
      (format t "~%Loaded ~D student(s) from ~S. (Skipped ~D)~%~%"
              (getf load-result :loaded) *db-filepath* (getf load-result :skipped))))
  
  (setf *unsaved-changes* nil)
  
  (loop
     (format t "========================================~%")
     (format t "       STUDENT MANAGEMENT SYSTEM        ~%")
     (format t "========================================~%")
     (format t "1. Add Student~%")
     (format t "2. Delete Student~%")
     (format t "3. Update Student~%")
     (format t "4. Search Student~%")
     (format t "5. List Students / Query Menu~%")
     (format t "6. Save Data~%")
     (format t "7. Exit~%")
     (format t "========================================~%")
     (when *unsaved-changes*
       (format t "(*) Notice: You have unsaved changes.~%"))
     
     (let ((choice (student-system.utils:prompt-read-number "Enter option (1-7): " :min 1 :max 7)))
       (cond
         ((= choice 1) (add-student-workflow))
         ((= choice 2) (delete-student-workflow))
         ((= choice 3) (update-student-workflow))
         ((= choice 4) (search-student-workflow))
         ((= choice 5) (list-students-workflow))
         ((= choice 6)
          (if (student-system.file:save-database-to-file *db-filepath*)
              (progn
                (format t "~%Database saved successfully to ~S!~%" *db-filepath*)
                (setf *unsaved-changes* nil))
              (format t "~%Error: Could not save database.~%")))
         ((= choice 7)
          (if *unsaved-changes*
              (let ((confirm (student-system.utils:prompt-read "You have unsaved changes. Save before exiting? (yes/no/cancel): ")))
                (cond
                  ((string-equal confirm "yes")
                   (if (student-system.file:save-database-to-file *db-filepath*)
                       (progn
                         (format t "Database saved. Goodbye!~%")
                         (return))
                       (format t "Save failed. Exit cancelled.~%")))
                  ((string-equal confirm "no")
                   (format t "Exiting without saving. Goodbye!~%")
                   (return))
                  (t
                   (format t "Exit cancelled.~%"))))
              (progn
                (format t "Goodbye!~%")
                (return))))))))
