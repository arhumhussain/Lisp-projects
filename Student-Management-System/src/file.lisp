(in-package :student-system.file)

;;; ============================================================================
;;; File Persistence Layer (S-Expression Serialization)
;;; ============================================================================

(defun validate-raw-record (record)
  "Validates a raw plist record loaded from disk against structural and domain constraints.

   Function Name: validate-raw-record
   Purpose: Verify the integrity of disk data.
   Inputs:
     - record: A list representation of a student.
   Outputs:
     - T if the record is structurally and semantically valid, NIL otherwise."
  (and (listp record)
       (let ((id (getf record :id))
             (name (getf record :name))
             (age (getf record :age))
             (department (getf record :department))
             (semester (getf record :semester))
             (cgpa (getf record :cgpa))
             (email (getf record :email)))
         (and (integerp id) (> id 0)
              (student-system.validation:valid-name-p name)
              (student-system.validation:valid-age-p age)
              (and (stringp department) (not (student-system.utils:string-empty-p department)))
              (student-system.validation:valid-semester-p semester)
              (student-system.validation:valid-cgpa-p cgpa)
              (student-system.validation:valid-email-p email)))))

(defun create-student-from-plist (plist)
  "Constructs a CLOS student object from a validated property list.

   Function Name: create-student-from-plist
   Purpose: Deserialization helper.
   Inputs:
     - plist: A valid property list.
   Outputs:
     - A student CLOS instance."
  (student-system.student:make-student
   :id (getf plist :id)
   :name (getf plist :name)
   :age (getf plist :age)
   :department (getf plist :department)
   :semester (getf plist :semester)
   :cgpa (getf plist :cgpa)
   :email (getf plist :email)))

(defun save-database-to-file (filename)
  "Saves all students in the database to a file in S-expression format.

   Function Name: save-database-to-file
   Purpose: Write current database state to disk.
   Inputs:
     - filename: The file path to write to.
   Outputs:
     - T if saved successfully, NIL if write error occurred."
  (handler-case
      (with-open-file (stream filename
                               :direction :output
                               :if-exists :supersede
                               :if-does-not-exist :create)
        (let ((*print-eval* nil)
              (students (student-system.database:list-all-students)))
          (dolist (student students)
            ;; Serialize as a plist representation
            (prin1 (list :id (student-system.student:student-id student)
                         :name (student-system.student:student-name student)
                         :age (student-system.student:student-age student)
                         :department (student-system.student:student-department student)
                         :semester (student-system.student:student-semester student)
                         :cgpa (student-system.student:student-cgpa student)
                         :email (student-system.student:student-email student))
                   stream)
            (terpri stream))
          (student-system.logger:log-event :info "Saved database (~A records) to ~A" (length students) filename)
          t))
    (error (e)
      (student-system.logger:log-event :error "Failed to save database to file: ~A" e)
      (format t "Error: Failed to save database to file: ~A~%" e)
      nil)))

(defun load-database-from-file (filename)
  "Loads and validates students from an S-expression file.
   Gracefully handles missing files by starting with an empty database.
   Handles individual corrupted records by skipping them.

   Function Name: load-database-from-file
   Purpose: Load database state from disk.
   Inputs:
     - filename: The file path to read from.
   Outputs:
     - A property list of (:loaded X :skipped Y) on success, or NIL on fatal disk read error."
  (unless (probe-file filename)
    (student-system.logger:log-event :warning "Data file ~S not found. Starting with empty database." filename)
    (format t "Warning: Data file ~S not found. Starting with empty database.~%" filename)
    (return-from load-database-from-file (list :loaded 0 :skipped 0)))

  (let ((loaded-count 0)
        (skipped-count 0)
        (*read-eval* nil))
    (handler-case
        (with-open-file (stream filename :direction :input)
          (student-system.database:clear-database)
          (loop
             (let ((raw-record (read stream nil :eof)))
               (if (eq raw-record :eof)
                   (return)
                   ;; Validate structural integrity
                   (if (validate-raw-record raw-record)
                       (let ((student (create-student-from-plist raw-record)))
                         (handler-case
                             (progn
                               (student-system.database:add-student student)
                               (incf loaded-count))
                           (error (e)
                             (student-system.logger:log-event :warning "Skipped duplicate/invalid record during load: ~S (Details: ~A)" raw-record e)
                             (format t "Validation Warning: Duplicate ID or insertion fail for ~S. Details: ~A~%" raw-record e)
                             (incf skipped-count))))
                       (progn
                         (student-system.logger:log-event :warning "Skipped corrupted/invalid record during load: ~S" raw-record)
                         (format t "Validation Warning: Skipping corrupted/invalid record ~S~%" raw-record)
                         (incf skipped-count))))))
          (student-system.logger:log-event :info "Loaded database from ~A (~A loaded, ~A skipped)" filename loaded-count skipped-count)
          (list :loaded loaded-count :skipped skipped-count))
      (error (e)
        (student-system.logger:log-event :error "Fatal error while loading database from ~A: ~A" filename e)
        (format t "Error: Fatal disk read error: ~A~%" e)
        nil))))
