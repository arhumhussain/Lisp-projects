(in-package #:medical-expert-system)

(defun display-patient-summary (patient)
  "Prints summary block of patient demographics."
  (print-horizontal-rule #\- 45)
  (format t "Patient Profile Details:~%")
  (format t "  Name   : ~A~%" (patient-name patient))
  (format t "  Age    : ~A years~%" (patient-age patient))
  (format t "  Gender : ~A~%" (patient-gender patient))
  (print-horizontal-rule #\- 45)
  (force-output))

(defun display-diagnosis-report (diagnosis session)
  "Wrapper presenting inference explanations."
  (explain-diagnosis diagnosis session)
  (force-output))

(defun display-knowledge-catalog ()
  "Prints overview list of active symptoms and target disease mappings."
  (print-header "Active Knowledge base Catalog")
  (format t "~%--- REGISTERED SYMPTOMS ---~%")
  (let ((symptoms (list-symptom-definitions)))
    (if (null symptoms)
        (format t "No symptoms defined in knowledge base.~%")
        (dolist (s symptoms)
          (format t "  ID: ~6A | Name: ~A (Severity default: ~A)~%"
                  (getf s :id) (getf s :name) (getf s :default-severity)))))
  
  (format t "~%--- REGISTERED DISEASES ---~%")
  (let ((diseases (list-disease-definitions)))
    (if (null diseases)
        (format t "No diseases defined in knowledge base.~%")
        (dolist (d diseases)
          (format t "  ID: ~6A | Name: ~A~%" (disease-id d) (disease-name d))
          (format t "    Description: ~A~%" (disease-description d))
          (format t "    Linked Symptoms: ~{~A~^, ~}~%~%" (disease-symptoms d)))))
  (print-horizontal-rule #\= 60)
  (force-output))
