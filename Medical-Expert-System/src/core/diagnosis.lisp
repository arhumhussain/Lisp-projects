(in-package #:medical-expert-system)

(defclass diagnosis ()
  ((patient :initarg :patient
            :reader diagnosis-patient
            :type patient
            :documentation "The patient associated with this diagnosis.")
   (matched-diseases :initarg :matched-diseases
                     :accessor diagnosis-matched-diseases
                     :type list
                     :initform nil
                     :documentation "Alist mapping disease instances to their final certainty factors (0.0 to 1.0).")
   (confidence-scores :initarg :confidence-scores
                      :accessor diagnosis-confidence-scores
                      :type list
                      :initform nil
                      :documentation "Alist of disease IDs to raw calculated confidence numbers.")
   (timestamp :initarg :timestamp
              :reader diagnosis-timestamp
              :type integer
              :initform (get-universal-time)
              :documentation "Universal timestamp when the diagnosis occurred."))
  (:documentation "Stores the diagnostic outcomes and certainty computations for a patient."))

(defmethod print-object ((self diagnosis) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "Patient: ~A, Matches: ~A, Time: ~A"
            (patient-name (diagnosis-patient self))
            (length (diagnosis-matched-diseases self))
            (format-timestamp (diagnosis-timestamp self)))))

(defun make-diagnosis (&key patient matched-diseases confidence-scores timestamp)
  "Creates a new diagnosis outcome report object."
  (unless (typep patient 'patient)
    (error 'validation-error :message "Diagnosis requires a valid patient instance."))
  (make-instance 'diagnosis 
                 :patient patient 
                 :matched-diseases matched-diseases 
                 :confidence-scores confidence-scores
                 :timestamp (or timestamp (get-universal-time))))
