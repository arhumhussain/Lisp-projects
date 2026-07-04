(in-package :student-system.database)

; In-Memory Database Layer

(defvar *database* nil
  "The in-memory database of students, represented as a list of student CLOS instances.")


(defun clear-database ()
  "Resets the in-memory database to empty.
   Purpose: Wipe database state (primarily for test isolation)."

  (setf *database* nil))


(defun search-student-by-id (id)
  "Search for a student by their unique integer ID.
   Purpose: Find a student by ID."
  
  (find id *database* :key #'student-system.student:student-id :test #'=))

(defun search-students-by-name (query)
  "Search for students whose names contain the query string (case-insensitive).

   Function Name: search-students-by-name
   Purpose: Find students by name substring.
   Inputs:
     - query: string to search for.
   Outputs: A list of matching student objects."
  (remove-if-not (lambda (student)
                   (search query (student-system.student:student-name student) :test #'char-equal))
                 *database*))

(defun add-student (student)
  "Adds a student to the database. Signals an error if the ID already exists.

   Function Name: add-student
   Purpose: Insert a student record.
   Inputs:
     - student: student CLOS object
   Outputs: The added student object, or signals an error."
  (let ((id (student-system.student:student-id student)))
    (if (search-student-by-id id)
        (progn
          (student-system.logger:log-event :warning "Failed to add student: ID ~A already exists." id)
          (error "Student with ID ~A already exists." id))
        (progn
          (push student *database*)
          (student-system.logger:log-event :info "Added student: ID ~A, Name: ~A" id (student-system.student:student-name student))
          student))))

(defun delete-student (id)
  "Deletes a student with the given ID from the database.

   Function Name: delete-student
   Purpose: Remove a student record.
   Inputs:
     - id: integer
   Outputs: T if deleted, NIL if not found."
  (if (search-student-by-id id)
      (progn
        (setf *database* (remove id *database* :key #'student-system.student:student-id :test #'=))
        (student-system.logger:log-event :info "Deleted student with ID ~A" id)
        t)
      (progn
        (student-system.logger:log-event :warning "Failed to delete student: ID ~A not found" id)
        nil)))

(defun update-student (id &key name age department semester cgpa email)
  "Updates specified fields of a student with the given ID.

   Function Name: update-student
   Purpose: Modify an existing student record in-place.
   Inputs:
     - id: integer
     - name, age, department, semester, cgpa, email: optional keyword arguments.
   Outputs: The updated student object, or NIL if not found."
  (let ((student (search-student-by-id id)))
    (if student
        (progn
          (when name (setf (student-system.student:student-name student) name))
          (when age (setf (student-system.student:student-age student) age))
          (when department (setf (student-system.student:student-department student) department))
          (when semester (setf (student-system.student:student-semester student) semester))
          (when cgpa (setf (student-system.student:student-cgpa student) cgpa))
          (when email (setf (student-system.student:student-email student) email))
          (student-system.logger:log-event :info "Updated student with ID ~A" id)
          student)
        (progn
          (student-system.logger:log-event :warning "Failed to update student: ID ~A not found" id)
          nil))))

(defun list-all-students ()
  "Returns the list of all students currently in the database.

   Function Name: list-all-students
   Purpose: Retrieve all records.
   Inputs: None
   Outputs: A list of student objects."
  *database*)

(defun sort-students-by (field &key (ascending t))
  "Returns a new sorted list of students without mutating the database itself.

   Function Name: sort-students-by
   Purpose: Sort student records by a specified field.
   Inputs:
     - field: keyword (:id, :name, :age, :cgpa)
     - ascending: boolean (default T)
   Outputs: A new sorted list of student objects."
  (let ((key-fn (ecase field
                  (:id #'student-system.student:student-id)
                  (:name #'student-system.student:student-name)
                  (:age #'student-system.student:student-age)
                  (:cgpa #'student-system.student:student-cgpa)))
        (comp-fn (ecase field
                   ((:id :age :cgpa) (if ascending #'< #'>))
                   (:name (if ascending #'string< #'string>)))))
    (stable-sort (copy-list *database*) comp-fn :key key-fn)))

(defun filter-students-by (field value)
  "Returns a list of students matching the filter criteria.

   Function Name: filter-students-by
   Purpose: Filter students by department (case-insensitive string match) or semester (exact match).
   Inputs:
     - field: keyword (:department, :semester)
     - value: value to match (string for department, integer for semester)
   Outputs: A list of matching student objects."
  (remove-if-not (lambda (student)
                   (ecase field
                     (:department (string-equal value (student-system.student:student-department student)))
                     (:semester (= value (student-system.student:student-semester student)))))
                 *database*))

(defun calculate-average-cgpa ()
  "Calculates the average CGPA of all students in the database.

   Function Name: calculate-average-cgpa
   Purpose: Compute the average CGPA.
   Inputs: None
   Outputs: A float representing the average CGPA, or 0.0 if database is empty."
  (if (null *database*)
      0.0
      (let ((total-cgpa (reduce #'+ *database* :key #'student-system.student:student-cgpa)))
        (coerce (/ total-cgpa (length *database*)) 'float))))
