(in-package #:medical-expert-system)

(defun explain-diagnosis (diagnosis session &optional (stream *standard-output*))
  "Prints a detailed clinical explanation detailing rule activations and certainty weights."
  (format stream "~%=== DIAGNOSTIC EXPLANATION REPORT ===~%")
  (format stream "Patient Name: ~A (Age: ~A, Gender: ~A)~%"
          (patient-name (diagnosis-patient diagnosis))
          (patient-age (diagnosis-patient diagnosis))
          (patient-gender (diagnosis-patient diagnosis)))
  (format stream "Date: ~A~%~%" (format-timestamp (diagnosis-timestamp diagnosis)))

  (format stream "Reported Symptoms:~%")
  (if (null (session-symptoms session))
      (format stream "  None reported.~%")
      (dolist (s (session-symptoms session))
        (format stream "  - ~A (Severity: ~A/10)~%" (symptom-name s) (symptom-severity s))))
  (format stream "~%")

  (format stream "Fired Rules and Certainty Contributions:~%")
  (let ((fired-rules (session-active-rules session)))
    (if (null fired-rules)
        (format stream "  No rules were triggered.~%~%")
        (dolist (r fired-rules)
          (let ((disease-def (find-disease-definition (rule-conclusion r))))
            (format stream "  Rule [~A]:~%" (rule-id r))
            (format stream "    If: ~A~%" (rule-premise r))
            (format stream "    Then conclude: ~A (Certainty Factor: ~,2F)~%"
                    (if disease-def (disease-name disease-def) (rule-conclusion r))
                    (rule-cf r))))))
  (format stream "~%")

  (format stream "Final Diagnostic Findings (Above threshold ~A):~%" *default-certainty-threshold*)
  (let ((matches (diagnosis-matched-diseases diagnosis)))
    (if (null matches)
        (format stream "  No disease candidates met the diagnostic certainty threshold.~%")
        (dolist (m matches)
          (let* ((disease (car m))
                 (cf (cdr m)))
            (format stream "  * ~A (CF: ~D% certainty)~%" 
                    (disease-name disease) 
                    (round (* cf 100)))
            (format stream "    Info: ~A~%" (disease-description disease))))))
  (format stream "=====================================~%")
  t)
