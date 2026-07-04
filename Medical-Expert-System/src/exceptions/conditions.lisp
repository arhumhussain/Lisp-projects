(in-package #:medical-expert-system)

(define-condition medical-expert-error (error)
  ((message :initarg :message
            :reader error-message
            :initform "An internal error occurred in the Medical Expert System."))
  (:report (lambda (condition stream)
             (format stream "~A" (error-message condition))))
  (:documentation "Base error condition for the entire Medical Expert System."))

(define-condition validation-error (medical-expert-error)
  ()
  (:report (lambda (condition stream)
             (format stream "Validation Error: ~A" (error-message condition))))
  (:documentation "Signaled when input format, bounds, or data rules are violated."))

(define-condition database-error (medical-expert-error)
  ()
  (:report (lambda (condition stream)
             (format stream "Database/Persistence Error: ~A" (error-message condition))))
  (:documentation "Signaled during data load, storage format issues, or serialization/deserialization failures."))

(define-condition inference-error (medical-expert-error)
  ()
  (:report (lambda (condition stream)
             (format stream "Inference Engine Error: ~A" (error-message condition))))
  (:documentation "Signaled when inconsistencies or processing faults occur during inference."))
