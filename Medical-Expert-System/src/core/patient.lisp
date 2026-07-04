(in-package #:medical-expert-system)

(defclass patient ()
  ((id :initarg :id
       :reader patient-id
       :type string
       :documentation "Unique identifier for the patient.")
   (name :initarg :name
         :accessor patient-name
         :type string
         :documentation "Full name of the patient.")
   (age :initarg :age
        :accessor patient-age
        :type integer
        :documentation "Age of the patient in years.")
   (gender :initarg :gender
           :accessor patient-gender
           :type string
           :documentation "Gender of the patient."))
  (:documentation "Represents a patient undergoing diagnosis."))

(defmethod print-object ((self patient) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "ID: ~A, Name: ~A, Age: ~A" 
            (patient-id self) 
            (patient-name self) 
            (patient-age self))))

(defun make-patient (&key name age gender id)
  "Constructs and validates a patient object."
  (let ((p-id (or id (generate-uuid)))
        (p-name (validate-string name "Patient Name"))
        (p-age (validate-range (validate-integer age "Patient Age") 
                               +min-patient-age+ +max-patient-age+ "Patient Age"))
        (p-gender (validate-string gender "Patient Gender")))
    (make-instance 'patient :id p-id :name p-name :age p-age :gender p-gender)))
