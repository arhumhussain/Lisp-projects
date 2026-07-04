(in-package #:medical-expert-system)

(defclass session ()
  ((id :initarg :id
       :reader session-id
       :type string
       :initform (generate-uuid)
       :documentation "Unique session identifier.")
   (patient :initarg :patient
            :accessor session-patient
            :type patient
            :documentation "The patient associated with the diagnostic session.")
   (symptoms :initarg :symptoms
             :accessor session-symptoms
             :type list
             :initform nil
             :documentation "List of symptom instances reported so far in the session.")
   (active-rules :initarg :active-rules
                 :accessor session-active-rules
                 :type list
                 :initform nil
                 :documentation "List of matched rules fired during the evaluation session."))
  (:documentation "Represents the active state of an ongoing diagnosis consultation."))

(defmethod print-object ((self session) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "Session ID: ~A, Patient: ~A, Symptoms: ~A"
            (session-id self)
            (patient-name (session-patient self))
            (length (session-symptoms self)))))

(defun make-session (&key patient symptoms active-rules id)
  "Initializes a new diagnosis session for a patient."
  (unless (typep patient 'patient)
    (error 'validation-error :message "Session requires a valid patient instance."))
  (make-instance 'session
                 :id (or id (generate-uuid))
                 :patient patient
                 :symptoms symptoms
                 :active-rules active-rules))

(defun session-add-symptom (session symptom)
  "Appends a symptom to the session symptom list, checking for duplicates."
  (unless (typep symptom 'symptom)
    (error 'validation-error :message "Invalid symptom type provided to session."))
  ;; Remove existing symptom with the same ID if any, and push new severity
  (setf (session-symptoms session)
        (cons symptom (remove (symptom-id symptom) 
                              (session-symptoms session) 
                              :key #'symptom-id 
                              :test #'string=)))
  session)
