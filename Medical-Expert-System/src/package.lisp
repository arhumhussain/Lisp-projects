(in-package #:cl-user)

(defpackage #:medical-expert-system
  (:use #:cl)
  (:nicknames #:med-system #:mes)
  ;; Configuration variables and parameters
  (:export #:*db-directory*
           #:*log-file-path*
           #:*default-certainty-threshold*
           #:configure-system)
  
  ;; Custom conditions and exception handling
  (:export #:medical-expert-error
           #:database-error
           #:validation-error
           #:inference-error
           #:error-message
           #:with-exception-handling)

  ;; Utilities & Logging
  (:export #:log-info
           #:log-warn
           #:log-error
           #:validate-string
           #:validate-integer
           #:validate-float
           #:validate-range)

  (:export #:patient
           #:patient-id
           #:patient-name
           #:patient-age
           #:patient-gender
           #:make-patient
           
           #:symptom
           #:symptom-id
           #:symptom-name
           #:symptom-severity
           #:make-symptom
           
           #:disease
           #:disease-id
           #:disease-name
           #:disease-description
           #:disease-symptoms
           #:make-disease
           
           #:diagnosis
           #:diagnosis-patient
           #:diagnosis-matched-diseases
           #:diagnosis-confidence-scores
           #:diagnosis-timestamp
           #:make-diagnosis
           
           #:session
           #:session-patient
           #:session-symptoms
           #:session-active-rules
           #:make-session
           #:session-add-symptom)

  ;; Knowledge Base Management
  (:export #:knowledge-base
           #:kb-diseases
           #:kb-symptoms
           #:kb-rules
           #:*kb*
           #:load-knowledge-base
           #:add-disease-to-kb
           #:add-symptom-to-kb
           #:add-rule-to-kb)

  ;; Inference Engine
  (:export #:rule
           #:rule-id
           #:rule-premise
           #:rule-conclusion
           #:rule-cf
           #:run-inference
           #:match-rules
           #:calculate-scores
           #:explain-diagnosis)

  ;; Persistence Layer
  (:export #:save-session
           #:load-session
           #:export-report)

  ;; UI / Entry Points
  (:export #:main
           #:start-ui
           #:clear-screen))
