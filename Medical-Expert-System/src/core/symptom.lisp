(in-package #:medical-expert-system)

(defclass symptom ()
  ((id :initarg :id
       :reader symptom-id
       :type string
       :documentation "Symptom identifier.")
   (name :initarg :name
         :reader symptom-name
         :type string
         :documentation "Descriptive name of the symptom.")
   (severity :initarg :severity
             :accessor symptom-severity
             :type integer
             :documentation "Severity of the symptom from 1 to 10."))
  (:documentation "Represents a physical symptom reported by a patient."))

(defmethod print-object ((self symptom) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~A (Severity: ~A)" 
            (symptom-name self) 
            (symptom-severity self))))

(defun make-symptom (&key id name severity)
  "Creates and validates a symptom instance."
  (let ((s-id (validate-string id "Symptom ID"))
        (s-name (validate-string name "Symptom Name"))
        (s-sev (validate-range (validate-integer severity "Symptom Severity")
                               +min-severity+ +max-severity+ "Symptom Severity")))
    (make-instance 'symptom :id s-id :name s-name :severity s-sev)))
