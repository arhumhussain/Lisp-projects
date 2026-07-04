(in-package #:medical-expert-system)

(defclass rule ()
  ((id :initarg :id
       :reader rule-id
       :type string
       :documentation "Unique identifier for the medical rule.")
   (premise :initarg :premise
            :reader rule-premise
            :type list
            :documentation "Logical expression defining rule prerequisites.")
   (conclusion :initarg :conclusion
               :reader rule-conclusion
               :type string
               :documentation "Target disease ID if the premise matches.")
   (cf :initarg :cf
       :reader rule-cf
       :type float
       :documentation "Certainty factor (0.0 to 1.0) associated with the rule conclusion.")))

(defmethod print-object ((self rule) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "Rule: ~A (conclusion: ~A, cf: ~,2F)"
            (rule-id self)
            (rule-conclusion self)
            (rule-cf self))))

(defun make-rule (&key id premise conclusion cf)
  "Creates and validates a medical decision rule."
  (let ((r-id (validate-string id "Rule ID"))
        (r-concl (validate-string conclusion "Rule Conclusion Disease ID"))
        (r-cf (validate-range (validate-float cf "Certainty Factor")
                              +min-certainty+ +max-certainty+ "Certainty Factor")))
    (unless (listp premise)
      (error 'validation-error :message "Rule premise must be a valid logical list structure."))
    (make-instance 'rule :id r-id :premise premise :conclusion r-concl :cf r-cf)))
