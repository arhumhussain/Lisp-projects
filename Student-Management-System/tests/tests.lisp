(defpackage :student-system.tests
  (:use :cl)
  (:export :run-tests))

(in-package :student-system.tests)

;;; ============================================================================
;;; Custom Lightweight Unit Testing Framework
;;; ============================================================================

(defvar *test-failures* 0
  "Tracks the number of failed assertions in the current test run.")

(defvar *test-passes* 0
  "Tracks the number of passed assertions in the current test run.")

(defmacro assert-true (expression message)
  "Asserts that expression evaluates to non-nil (true).
   
   Macro Name: assert-true
   Purpose: Verify boolean conditions in tests.
   Inputs:
     - expression: Code form to evaluate.
     - message: Explanation string for the test case."
  `(if ,expression
       (progn
         (incf *test-passes*)
         (format t "  [PASS] ~A~%" ,message))
       (progn
         (incf *test-failures*)
         (format t "  [FAIL] ~A~%" ,message))))

(defmacro assert-equal (val1 val2 message)
  "Asserts that val1 and val2 are equal (using equal).

   Macro Name: assert-equal
   Purpose: Verify structural equality of values.
   Inputs:
     - val1: Actual result form.
     - val2: Expected result form.
     - message: Explanation string for the test case."
  `(let ((v1 ,val1)
         (v2 ,val2))
     (if (equal v1 v2)
         (progn
           (incf *test-passes*)
           (format t "  [PASS] ~A~%" ,message))
         (progn
           (incf *test-failures*)
           (format t "  [FAIL] ~A (Expected ~S, got ~S)~%" ,message v2 v1)))))

;;; ============================================================================
;;; Test Suites
;;; ============================================================================

(defun test-utilities ()
  "Runs test cases for the utility functions in student-system.utils.

   Function Name: test-utilities
   Purpose: Validate string cleaning and safe numeric parsing.
   Inputs: None
   Outputs: Prints pass/fail details of utility tests."
  (format t "--- Testing Utilities ---~%")
  
  ;; 1. String Trimming Tests
  (assert-equal (student-system.utils:string-trim-whitespace "  hello  ") "hello"
                "string-trim-whitespace trims leading/trailing spaces")
  (assert-equal (student-system.utils:string-trim-whitespace "hello") "hello"
                "string-trim-whitespace does not change clean strings")
  
  ;; 2. Empty String Detection Tests
  (assert-true (student-system.utils:string-empty-p "   ")
               "string-empty-p detects whitespace-only strings")
  (assert-true (student-system.utils:string-empty-p "")
               "string-empty-p detects empty strings")
  (assert-true (not (student-system.utils:string-empty-p "abc"))
               "string-empty-p detects non-empty strings")
  
  ;; 3. Safe Integer Parsing Tests
  (assert-equal (student-system.utils::safe-parse-integer "123") 123
                "safe-parse-integer parses valid integer")
  (assert-equal (student-system.utils::safe-parse-integer "123a") nil
                "safe-parse-integer returns nil on junk suffix")
  (assert-equal (student-system.utils::safe-parse-integer "abc") nil
                "safe-parse-integer returns nil on non-numeric")
  
  ;; 4. Safe Float Parsing Tests
  (assert-equal (student-system.utils::safe-parse-float "12.34") 12.34
                "safe-parse-float parses valid float")
  (assert-equal (student-system.utils::safe-parse-float "12") 12.0
                "safe-parse-float coerces integer to float")
  (assert-equal (student-system.utils::safe-parse-float "abc") nil
                "safe-parse-float returns nil on non-numeric"))

(defun test-student-and-validation ()
  "Runs test cases for student object creation and field validation predicates.

   Function Name: test-student-and-validation
   Purpose: Validate student constructors and validation rules.
   Inputs: None
   Outputs: Prints pass/fail details of student and validation tests."
  (format t "--- Testing Student CLOS Class & Validation ---~%")
  ;; 1. Class Instantiation & Accessors
  (let ((stud (student-system.student:make-student
               :id 1
               :name "John Doe"
               :age 20
               :department "Computer Science"
               :semester 3
               :cgpa 3.8
               :email "john.doe@example.com")))
    (assert-equal (student-system.student:student-id stud) 1 "student-id accessor works")
    (assert-equal (student-system.student:student-name stud) "John Doe" "student-name accessor works")
    (assert-equal (student-system.student:student-age stud) 20 "student-age accessor works")
    (assert-equal (student-system.student:student-department stud) "Computer Science" "student-department accessor works")
    (assert-equal (student-system.student:student-semester stud) 3 "student-semester accessor works")
    (assert-equal (student-system.student:student-cgpa stud) 3.8 "student-cgpa accessor works")
    (assert-equal (student-system.student:student-email stud) "john.doe@example.com" "student-email accessor works"))

  ;; 2. Name Validation
  (assert-true (student-system.validation:valid-name-p "Alice") "valid-name-p accepts normal name")
  (assert-true (not (student-system.validation:valid-name-p "")) "valid-name-p rejects empty name")
  (assert-true (not (student-system.validation:valid-name-p "   ")) "valid-name-p rejects whitespace-only name")

  ;; 3. Age Validation
  (assert-true (student-system.validation:valid-age-p 18) "valid-age-p accepts age 18")
  (assert-true (student-system.validation:valid-age-p 15) "valid-age-p accepts boundary age 15")
  (assert-true (student-system.validation:valid-age-p 100) "valid-age-p accepts boundary age 100")
  (assert-true (not (student-system.validation:valid-age-p 14)) "valid-age-p rejects age below 15")
  (assert-true (not (student-system.validation:valid-age-p 101)) "valid-age-p rejects age above 100")

  ;; 4. Semester Validation
  (assert-true (student-system.validation:valid-semester-p 1) "valid-semester-p accepts semester 1")
  (assert-true (student-system.validation:valid-semester-p 10) "valid-semester-p accepts semester 10")
  (assert-true (not (student-system.validation:valid-semester-p 0)) "valid-semester-p rejects semester 0")
  (assert-true (not (student-system.validation:valid-semester-p 11)) "valid-semester-p rejects semester 11")

  ;; 5. CGPA Validation
  (assert-true (student-system.validation:valid-cgpa-p 3.5) "valid-cgpa-p accepts cgpa 3.5")
  (assert-true (student-system.validation:valid-cgpa-p 0.0) "valid-cgpa-p accepts boundary cgpa 0.0")
  (assert-true (student-system.validation:valid-cgpa-p 4.0) "valid-cgpa-p accepts boundary cgpa 4.0")
  (assert-true (not (student-system.validation:valid-cgpa-p -0.1)) "valid-cgpa-p rejects negative cgpa")
  (assert-true (not (student-system.validation:valid-cgpa-p 4.1)) "valid-cgpa-p rejects cgpa > 4.0")

  ;; 6. Email Validation
  (assert-true (student-system.validation:valid-email-p "test@example.com") "valid-email-p accepts valid email")
  (assert-true (not (student-system.validation:valid-email-p "testexample.com")) "valid-email-p rejects missing @")
  (assert-true (not (student-system.validation:valid-email-p "test@")) "valid-email-p rejects missing domain after @")
  (assert-true (not (student-system.validation:valid-email-p "@example.com")) "valid-email-p rejects missing local part before @")
  (assert-true (not (student-system.validation:valid-email-p "test@example")) "valid-email-p rejects missing dot after @")
  (assert-true (not (student-system.validation:valid-email-p "test@.com")) "valid-email-p rejects dot immediately after @")
  (assert-true (not (student-system.validation:valid-email-p "test@example.")) "valid-email-p rejects dot at the end")
  (assert-true (not (student-system.validation:valid-email-p "test@@example.com")) "valid-email-p rejects multiple @ symbols"))

(defun test-database ()
  "Runs test cases for the database operations.

   Function Name: test-database
   Purpose: Validate database CRUD, sorting, filtering, and aggregates.
   Inputs: None
   Outputs: Prints pass/fail details of database tests."
  (format t "--- Testing Database Operations ---~%")
  ;; Reset database first
  (student-system.database:clear-database)
  (assert-equal (length (student-system.database:list-all-students)) 0
                "Database is empty after clear-database")

  ;; 1. Add Student
  (let ((s1 (student-system.student:make-student
             :id 101 :name "Alice Smith" :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "alice@example.com"))
        (s2 (student-system.student:make-student
             :id 102 :name "Bob Jones" :age 22 :department "EE" :semester 4 :cgpa 3.8 :email "bob@example.com"))
        (s3 (student-system.student:make-student
             :id 103 :name "Charlie Smith" :age 21 :department "CS" :semester 2 :cgpa 3.2 :email "charlie@example.com")))
    
    (assert-true (student-system.database:add-student s1) "Add student Alice successfully")
    (assert-true (student-system.database:add-student s2) "Add student Bob successfully")
    (assert-true (student-system.database:add-student s3) "Add student Charlie successfully")
    
    (assert-equal (length (student-system.database:list-all-students)) 3
                  "Database contains 3 students")
    
    ;; Test duplicate ID handling
    (assert-true (handler-case
                     (progn
                       (student-system.database:add-student s1)
                       nil) ; Should not reach here
                   (error () t))
                 "add-student signals an error on duplicate ID")

    ;; 2. Search ID
    (let ((found (student-system.database:search-student-by-id 101)))
      (assert-true found "Search by ID 101 finds student")
      (assert-equal (student-system.student:student-name found) "Alice Smith" "Found student name matches Alice Smith"))
    (assert-equal (student-system.database:search-student-by-id 999) nil "Search by ID 999 returns NIL")

    ;; 3. Search Name (case-insensitive substring)
    (let ((results (student-system.database:search-students-by-name "smith")))
      (assert-equal (length results) 2 "Search name 'smith' returns 2 students")
      (assert-true (find 101 results :key #'student-system.student:student-id) "Search contains Alice")
      (assert-true (find 103 results :key #'student-system.student:student-id) "Search contains Charlie"))

    ;; 4. Filter Students
    (let ((cs-students (student-system.database:filter-students-by :department "cs")))
      (assert-equal (length cs-students) 2 "Filter by department 'CS' returns 2 students"))
    (let ((sem4-students (student-system.database:filter-students-by :semester 4)))
      (assert-equal (length sem4-students) 1 "Filter by semester 4 returns 1 student"))

    ;; 5. Sort Students (demonstrating pure sorting)
    (let ((sorted-by-cgpa (student-system.database:sort-students-by :cgpa :ascending t)))
      (assert-equal (student-system.student:student-id (first sorted-by-cgpa)) 103 "Lowest CGPA belongs to Charlie (103)")
      (assert-equal (student-system.student:student-id (third sorted-by-cgpa)) 102 "Highest CGPA belongs to Bob (102)"))
    
    ;; Verify original database order is unaffected (pure sorting test)
    (let ((first-in-db (first (student-system.database:list-all-students))))
      (assert-equal (student-system.student:student-id first-in-db) 103
                    "Original database order remains unaffected by sorting"))

    ;; 6. Calculate Average CGPA
    (assert-equal (student-system.database:calculate-average-cgpa) 3.5
                  "Average CGPA calculation is accurate ((3.5 + 3.8 + 3.2)/3 = 3.5)")

    ;; 7. Update Student
    (let ((updated (student-system.database:update-student 101 :age 21 :cgpa 3.6)))
      (assert-true updated "Update student 101 returns non-nil")
      (assert-equal (student-system.student:student-age updated) 21 "Age updated to 21")
      (assert-equal (student-system.student:student-cgpa updated) 3.6 "CGPA updated to 3.6"))

    ;; 8. Delete Student
    (assert-true (student-system.database:delete-student 102) "Delete student 102 returns true")
    (assert-equal (length (student-system.database:list-all-students)) 2 "Database now has 2 students")
    (assert-equal (student-system.database:delete-student 102) nil "Search for deleted ID 102 returns NIL")
    (assert-equal (student-system.database:delete-student 999) nil "Deleting non-existent student returns NIL")))

(defun test-persistence ()
  "Runs test cases for the file saving and loading persistence logic.

   Function Name: test-persistence
   Purpose: Validate database serialization, deserialization, missing file, and corrupt data behavior.
   Inputs: None
   Outputs: Prints pass/fail details of persistence tests."
  (format t "--- Testing Persistence Operations ---~%")
  
  (let ((temp-db-file "temp-students-test.db")
        (temp-corrupt-file "temp-students-corrupt-test.db"))
    
    ;; Ensure clean state and delete temp files if they exist
    (when (probe-file temp-db-file) (delete-file temp-db-file))
    (when (probe-file temp-corrupt-file) (delete-file temp-corrupt-file))
    (student-system.database:clear-database)
    
    ;; 1. Test missing file handling
    (let ((result (student-system.file:load-database-from-file "nonexistent-file.db")))
      (assert-equal (getf result :loaded) 0 "Loading nonexistent file reports 0 loaded")
      (assert-equal (getf result :skipped) 0 "Loading nonexistent file reports 0 skipped")
      (assert-equal (length (student-system.database:list-all-students)) 0 "Database is empty after loading missing file"))
    
    ;; 2. Test saving and loading valid data
    (let ((s1 (student-system.student:make-student
               :id 201 :name "David Miller" :age 19 :department "ME" :semester 1 :cgpa 3.9 :email "david@example.com"))
          (s2 (student-system.student:make-student
               :id 202 :name "Emily Davis" :age 21 :department "EE" :semester 5 :cgpa 3.7 :email "emily@example.com")))
      (student-system.database:add-student s1)
      (student-system.database:add-student s2)
      
      (assert-true (student-system.file:save-database-to-file temp-db-file) "Save database to file succeeds")
      
      ;; Clear database and verify load
      (student-system.database:clear-database)
      (let ((load-result (student-system.file:load-database-from-file temp-db-file)))
        (assert-equal (getf load-result :loaded) 2 "Loaded 2 records back successfully")
        (assert-equal (getf load-result :skipped) 0 "Skipped 0 records during load")
        (assert-equal (length (student-system.database:list-all-students)) 2 "Database has 2 students in memory after load")
        
        ;; Verify values are correctly preserved
        (let ((loaded-s1 (student-system.database:search-student-by-id 201)))
          (assert-true loaded-s1 "Found loaded student 201")
          (assert-equal (student-system.student:student-name loaded-s1) "David Miller" "Name is preserved")
          (assert-equal (student-system.student:student-cgpa loaded-s1) 3.9 "CGPA is preserved")
          (assert-equal (student-system.student:student-email loaded-s1) "david@example.com" "Email is preserved"))))

    ;; 3. Test validation and corrupted record skipping
    ;; Write a file directly with valid and corrupt plists
    (with-open-file (out temp-corrupt-file :direction :output :if-exists :supersede :if-does-not-exist :create)
      ;; Record 1: Valid
      (prin1 '(:id 301 :name "Valid Guy" :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "valid@example.com") out)
      (terpri out)
      ;; Record 2: Invalid age (corrupt)
      (prin1 '(:id 302 :name "Invalid Age" :age 10 :department "CS" :semester 2 :cgpa 3.5 :email "invalid@example.com") out)
      (terpri out)
      ;; Record 3: Invalid email (corrupt)
      (prin1 '(:id 303 :name "Invalid Email" :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "bad-email") out)
      (terpri out)
      ;; Record 4: Missing field - name (corrupt)
      (prin1 '(:id 304 :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "missing@example.com") out)
      (terpri out)
      ;; Record 5: Valid but duplicate ID to Record 1 (corrupt)
      (prin1 '(:id 301 :name "Duplicate ID" :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "dup@example.com") out)
      (terpri out))
    
    (student-system.database:clear-database)
    (let ((corrupt-result (student-system.file:load-database-from-file temp-corrupt-file)))
      (assert-equal (getf corrupt-result :loaded) 1 "Loads exactly 1 valid record")
      (assert-equal (getf corrupt-result :skipped) 4 "Skips exactly 4 invalid/duplicate records")
      (assert-equal (length (student-system.database:list-all-students)) 1 "Database has only 1 student in memory")
      (let ((only-student (first (student-system.database:list-all-students))))
        (assert-equal (student-system.student:student-id only-student) 301 "Loaded student has ID 301")
        (assert-equal (student-system.student:student-name only-student) "Valid Guy" "Loaded student has name 'Valid Guy'")))
    
    ;; Clean up temp files
    (when (probe-file temp-db-file) (delete-file temp-db-file))
    (when (probe-file temp-corrupt-file) (delete-file temp-corrupt-file))))

(defun test-presentation ()
  "Runs test cases for the presentation layer rendering.

   Function Name: test-presentation
   Purpose: Verify that ASCII table printing executes without exceptions.
   Inputs: None
   Outputs: Prints pass/fail details of presentation tests."
  (format t "--- Testing Presentation Layer ---~%")
  (let ((s1 (student-system.student:make-student
             :id 999 :name "Test Student" :age 20 :department "CS" :semester 2 :cgpa 3.5 :email "test@example.com")))
    (assert-true (progn (student-system.menu::print-students-table (list s1)) t)
                 "print-students-table renders valid student records without error")
    (assert-true (progn (student-system.menu::print-students-table nil) t)
                 "print-students-table handles empty lists without error")))

(defun test-logging ()
  "Runs test cases for the event logging system.

   Function Name: test-logging
   Purpose: Validate logger functionality.
   Inputs: None
   Outputs: Prints pass/fail details of logging tests."
  (format t "--- Testing Event Logger ---~%")
  (let ((temp-log-file #P"temp-app-test.log"))
    ;; Clean up first
    (when (probe-file temp-log-file) (delete-file temp-log-file))
    
    (let ((student-system.logger:*log-file* temp-log-file))
      ;; 1. Test basic logging
      (student-system.logger:log-event :info "Test info message: ~A" "hello")
      (student-system.logger:log-event :warning "Test warning message: ~D" 42)
      (student-system.logger:log-event :error "Test error message")
      
      (assert-true (probe-file temp-log-file) "Log file was successfully created")
      
      ;; 2. Read contents and verify format
      (with-open-file (stream temp-log-file :direction :input)
        (let ((line1 (read-line stream nil :eof))
              (line2 (read-line stream nil :eof))
              (line3 (read-line stream nil :eof))
              (line4 (read-line stream nil :eof)))
          
          (assert-true (not (eq line1 :eof)) "First log line exists")
          (assert-true (search "[INFO] Test info message: hello" line1)
                       "First log line contains correct level and formatted message")
          (assert-true (and (> (length line1) 25)
                            (char= (char line1 0) #\[)
                            (char= (char line1 20) #\]))
                       "First log line has a valid bracketed timestamp prefix")
          
          (assert-true (not (eq line2 :eof)) "Second log line exists")
          (assert-true (search "[WARNING] Test warning message: 42" line2)
                       "Second log line contains correct level and formatted message")
          
          (assert-true (not (eq line3 :eof)) "Third log line exists")
          (assert-true (search "[ERROR] Test error message" line3)
                       "Third log line contains correct level and formatted message")
          
          (assert-equal line4 :eof "Only three log lines were written")))
      
      ;; Clean up
      (when (probe-file temp-log-file) (delete-file temp-log-file)))))

;;; ============================================================================
;;; Test Runner Entry Point
;;; ============================================================================

(defun run-tests ()
  "Clears statistics and runs all tests in the system.

   Function Name: run-tests
   Purpose: Execute all test suites and report statistics.
   Inputs: None
   Outputs: T if all tests passed, NIL if any failed."
  (setf *test-failures* 0
        *test-passes* 0)
  (format t "==================================================~%")
  (format t "Starting Test Suite Execution~%")
  (format t "==================================================~%")
  
  (test-utilities)
  (test-student-and-validation)
  (test-database)
  (test-persistence)
  (test-presentation)
  (test-logging)
  
  (format t "==================================================~%")
  (format t "Test Results: Passes: ~D, Failures: ~D~%" *test-passes* *test-failures*)
  (format t "==================================================~%")
  
  (if (zerop *test-failures*)
      t
      nil))
