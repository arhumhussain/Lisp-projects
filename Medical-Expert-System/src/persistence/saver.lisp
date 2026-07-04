(in-package #:medical-expert-system)

(defun save-symptoms-db (&optional (kb *kb*))
  "Serializes symptoms definition list into database file."
  (let ((symptoms nil))
    (maphash (lambda (k v)
               (declare (ignore k))
               (push v symptoms))
             (kb-symptoms kb))
    (write-sexp-file *symptoms-file-path* (nreverse symptoms))))

(defun save-diseases-db (&optional (kb *kb*))
  "Serializes disease objects into database file."
  (let ((diseases nil))
    (maphash (lambda (k v)
               (declare (ignore k))
               (push (list :id (disease-id v)
                           :name (disease-name v)
                           :description (disease-description v)
                           :symptoms (disease-symptoms v))
                     diseases))
             (kb-diseases kb))
    (write-sexp-file *diseases-file-path* (nreverse diseases))))

(defun save-rules-db (&optional (kb *kb*))
  "Serializes rules list into database file."
  (let ((rules nil))
    (dolist (r (kb-rules kb))
      (push (list :id (rule-id r)
                  :premise (rule-premise r)
                  :conclusion (rule-conclusion r)
                  :cf (rule-cf r))
            rules))
    (write-sexp-file *rules-file-path* (nreverse rules))))

(defun save-system-knowledge-base (&optional (kb *kb*))
  "Saves all components of the knowledge base to disk."
  (with-exception-handling
    (save-symptoms-db kb)
    (save-diseases-db kb)
    (save-rules-db kb)
    (log-info "Knowledge base successfully written to disk.")
    t))

(defun export-report (diagnosis session filename)
  "Exports a full diagnostic report file in text format."
  (let ((filepath (merge-pathnames filename *db-directory*)))
    (handler-case
        (progn
          (ensure-directories-exist filepath)
          (with-open-file (stream filepath
                                  :direction :output
                                  :if-exists :supersede
                                  :if-does-not-exist :create)
            (explain-diagnosis diagnosis session stream))
          (log-info "Diagnosis report successfully exported to ~A" filepath)
          t)
      (error (c)
        (error 'database-error :message (format nil "Failed to export report ~A: ~A" filepath c))))))
