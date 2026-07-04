(in-package #:medical-expert-system)

(defclass knowledge-base ()
  ((diseases :initform (make-hash-table :test 'equal)
             :reader kb-diseases
             :documentation "Hash table mapping disease IDs to disease instances.")
   (symptoms :initform (make-hash-table :test 'equal)
             :reader kb-symptoms
             :documentation "Hash table mapping symptom IDs to symptom definitions.")
   (rules :initform nil
          :accessor kb-rules
          :documentation "List of registered rule instances."))
  (:documentation "Stores the operational dictionaries and inference rules of the system."))

(defvar *kb* (make-instance 'knowledge-base)
  "Active operational knowledge base instance.")

(defun clear-knowledge-base (&optional (kb *kb*))
  "Clears all loaded schemas, rules, and mappings."
  (clrhash (kb-diseases kb))
  (clrhash (kb-symptoms kb))
  (setf (kb-rules kb) nil)
  kb)

(defun add-disease-to-kb (disease &optional (kb *kb*))
  "Registers a disease instance in the knowledge base."
  (unless (typep disease 'disease)
    (error 'validation-error :message "Object is not of type 'disease'."))
  (setf (gethash (disease-id disease) (kb-diseases kb)) disease)
  disease)

(defun add-symptom-to-kb (id name default-severity &optional (kb *kb*))
  "Registers a symptom definition in the knowledge base."
  (let ((symptom-def (list :id id :name name :default-severity default-severity)))
    (setf (gethash id (kb-symptoms kb)) symptom-def)
    symptom-def))

(defun add-rule-to-kb (rule &optional (kb *kb*))
  "Appends an inference rule to the knowledge base, avoiding duplicate IDs."
  (unless (typep rule 'rule)
    (error 'validation-error :message "Object is not of type 'rule'."))
  ;; Remove rule with matching ID if already present
  (setf (kb-rules kb)
        (cons rule (remove (rule-id rule) (kb-rules kb) :key #'rule-id :test #'string=)))
  rule)

(defun load-knowledge-base (&key symptoms diseases rules (kb *kb*))
  "Loads catalogs and rule arrays into the given knowledge base target."
  (clear-knowledge-base kb)
  ;; Load symptoms list: list of (:id name default-severity)
  (dolist (s symptoms)
    (add-symptom-to-kb (getf s :id) (getf s :name) (getf s :default-severity) kb))
  ;; Load diseases: list of disease instances or plist representations
  (dolist (d diseases)
    (if (typep d 'disease)
        (add-disease-to-kb d kb)
        (add-disease-to-kb (make-disease :id (getf d :id)
                                         :name (getf d :name)
                                         :description (getf d :description)
                                         :symptoms (getf d :symptoms))
                           kb)))
  ;; Load rules: list of rule instances or plist representations
  (dolist (r rules)
    (if (typep r 'rule)
        (add-rule-to-kb r kb)
        (add-rule-to-kb (make-rule :id (getf r :id)
                                   :premise (getf r :premise)
                                   :conclusion (getf r :conclusion)
                                   :cf (getf r :cf))
                        kb)))
  (log-info "Knowledge base loaded: ~A symptoms, ~A diseases, ~A rules."
            (hash-table-count (kb-symptoms kb))
            (hash-table-count (kb-diseases kb))
            (length (kb-rules kb)))
  kb)
