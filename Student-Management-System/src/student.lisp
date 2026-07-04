(in-package :student-system.student)

;;; ============================================================================
;;; Student Class and Methods (CLOS)
;;; ============================================================================

(defclass student ()
  ((id
    :initarg :id
    :accessor student-id
    :type integer
    :documentation "Unique identifier for the student.")
   (name
    :initarg :name
    :accessor student-name
    :type string
    :documentation "Full name of the student.")
   (age
    :initarg :age
    :accessor student-age
    :type integer
    :documentation "Age of the student.")
   (department
    :initarg :department
    :accessor student-department
    :type string
    :documentation "Department of study.")
   (semester
    :initarg :semester
    :accessor student-semester
    :type integer
    :documentation "Current semester of enrollment.")
   (cgpa
    :initarg :cgpa
    :accessor student-cgpa
    :type float
    :documentation "Cumulative Grade Point Average (0.0 to 4.0).")
   (email
    :initarg :email
    :accessor student-email
    :type string
    :documentation "Email address of the student."))
  (:documentation "Represents a student record in the management system."))

(defun make-student (&key id name age department semester cgpa email)
  "Creates and returns a new student instance.

   Function Name: make-student
   Purpose: Constructor for student objects.
   Inputs:
     - id: positive integer
     - name: string
     - age: integer
     - department: string
     - semester: integer
     - cgpa: float
     - email: string
   Outputs: A new instance of the student class."
  (make-instance 'student
                 :id id
                 :name name
                 :age age
                 :department department
                 :semester semester
                 :cgpa cgpa
                 :email email))

(defun print-student-details (student)
  "Prints the details of a student record in a readable format.

   Function Name: print-student-details
   Purpose: Render student slot values to standard output.
   Inputs:
     - student: An instance of the student class.
   Outputs: Prints to standard output, returns NIL."
  (format t "ID:         ~A~%" (student-id student))
  (format t "Name:       ~A~%" (student-name student))
  (format t "Age:        ~D~%" (student-age student))
  (format t "Department: ~A~%" (student-department student))
  (format t "Semester:   ~D~%" (student-semester student))
  (format t "CGPA:       ~,2F~%" (student-cgpa student))
  (format t "Email:      ~A~%" (student-email student))
  (format t "----------------------------------------~%"))
