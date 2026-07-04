(in-package #:medical-expert-system)

(defun create-patient-screen ()
  "Prompts user through patient enrollment details."
  (print-header "Patient Enrollment")
  (let ((name (prompt-read-string "Enter Patient Name"))
        (age (prompt-read-range "Enter Patient Age" +min-patient-age+ +max-patient-age+))
        (gender (prompt-read-string "Enter Patient Gender")))
    (make-patient :name name :age age :gender gender)))

(defun select-symptoms-loop (session)
  "Loops prompting user to attach symptoms with severity to the current diagnosis session."
  (let ((definitions (list-symptom-definitions)))
    (if (null definitions)
        (progn
          (print-alert "Knowledge base has no symptom definitions loaded! Load KB first." :type :error)
          nil)
        (loop
           (clear-screen)
           (print-header "Symptom Log Entry")
           (format t "Current Logged Symptoms:~%")
           (if (null (session-symptoms session))
               (format t "  (None logged yet)~%")
               (dolist (s (session-symptoms session))
                 (format t "  - ~A [Severity: ~A]~%" (symptom-name s) (symptom-severity s))))
           (print-horizontal-rule #\- 45)
           
           (let ((choice (prompt-read-choice "Select a symptom to add/update, or finish:"
                                             (append (mapcar (lambda (d) (getf d :name)) definitions)
                                                     (list "Done adding symptoms, evaluate diagnosis")))))
             (if (= choice (length definitions))
                 (return t) ; Exit loop
                 (let* ((selected-def (nth choice definitions))
                        (sym-id (getf selected-def :id))
                        (sym-name (getf selected-def :name))
                        (severity (prompt-read-range (format nil "Enter severity for '~A'" sym-name)
                                                     +min-severity+ +max-severity+)))
                   (session-add-symptom session 
                                        (make-symptom :id sym-id :name sym-name :severity severity)))))))))

(defun run-diagnosis-session-screen ()
  "Runs patient diagnosis wizard session."
  (let ((patient (handler-case (create-patient-screen)
                   (validation-error (c)
                     (print-alert (error-message c) :type :error)
                     (return-from run-diagnosis-session-screen nil)))))
    (display-patient-summary patient)
    (let ((session (make-session :patient patient)))
      (when (select-symptoms-loop session)
        (if (null (session-symptoms session))
            (print-alert "No symptoms entered, aborting evaluation." :type :warning)
            (let ((diag (run-inference session)))
              (clear-screen)
              (print-header "DIAGNOSTIC OUTCOMES")
              (display-diagnosis-report diag session)
              
              (let ((export-choice (prompt-read-choice "Would you like to export this report to disk?"
                                                       (list "Yes, export report" "No, return to main menu"))))
                (when (= export-choice 0)
                  (let ((filename (prompt-read-string "Enter export filename (e.g. report.txt)")))
                    (export-report diag session filename)
                    (print-alert "Report exported successfully." :type :success)))
                diag)))))))
