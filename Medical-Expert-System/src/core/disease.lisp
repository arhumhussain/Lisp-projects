(in-package #:medical-expert-system)

(defclass disease ()
  ((id :initarg :id
       :reader disease-id
       :type string
       :documentation "Disease identifier.")
   (name :initarg :name
         :reader disease-name
         :type string
         :documentation "Common name of the disease.")
   (description :initarg :description
                :reader disease-description
                :type string
                :documentation "Short medical description of the disease.")
   (symptoms :initarg :symptoms
             :accessor disease-symptoms
             :type list
             :documentation "List of symptom IDs characteristic of this disease."))
  (:documentation "Represents a target medical diagnosis."))

(defmethod print-object ((self disease) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "Disease: ~A" (disease-name self))))

(defun make-disease (&key id name description symptoms)
  "Creates and validates a disease instance."
  (let ((d-id (validate-string id "Disease ID"))
        (d-name (validate-string name "Disease Name"))
        (d-desc (validate-string description "Disease Description")))
    (make-instance 'disease :id d-id :name d-name :description d-desc :symptoms symptoms)))
