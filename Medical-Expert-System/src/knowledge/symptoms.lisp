(in-package #:medical-expert-system)

(defun register-symptom-definition (id name &optional (default-severity 5) (kb *kb*))
  "Adds a symptom definition to the knowledge base catalog."
  (let ((clean-id (validate-string id "Symptom Definition ID"))
        (clean-name (validate-string name "Symptom Definition Name"))
        (clean-sev (validate-range (validate-integer default-severity "Default Severity")
                                   +min-severity+ +max-severity+ "Default Severity")))
    (add-symptom-to-kb clean-id clean-name clean-sev kb)
    clean-id))

(defun find-symptom-definition (id &optional (kb *kb*))
  "Finds a symptom definition in the catalog by ID."
  (gethash id (kb-symptoms kb)))

(defun list-symptom-definitions (&optional (kb *kb*))
  "Returns a list of all registered symptom definitions."
  (let ((symptoms nil))
    (maphash (lambda (k v)
               (declare (ignore k))
               (push v symptoms))
             (kb-symptoms kb))
    (sort symptoms #'string< :key (lambda (x) (getf x :id)))))
