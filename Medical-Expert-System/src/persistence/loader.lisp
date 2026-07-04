(in-package #:medical-expert-system)

(defun load-symptoms-db ()
  "Loads symptoms registry from file."
  (if (probe-file *symptoms-file-path*)
      (read-sexp-file *symptoms-file-path*)
      (progn
        (log-warn "Symptoms database file ~A not found, using empty schema." *symptoms-file-path*)
        nil)))

(defun load-diseases-db ()
  "Loads diseases registry from file."
  (if (probe-file *diseases-file-path*)
      (read-sexp-file *diseases-file-path*)
      (progn
        (log-warn "Diseases database file ~A not found, using empty schema." *diseases-file-path*)
        nil)))

(defun load-rules-db ()
  "Loads inference rules from file."
  (if (probe-file *rules-file-path*)
      (read-sexp-file *rules-file-path*)
      (progn
        (log-warn "Rules database file ~A not found, using empty schema." *rules-file-path*)
        nil)))

(defun load-system-knowledge-base (&optional (kb *kb*))
  "Ties symptoms, diseases, and rules loader paths together and loads them into KB."
  (with-exception-handling
    (let ((symptoms (load-symptoms-db))
          (diseases (load-diseases-db))
          (rules (load-rules-db)))
      (load-knowledge-base :symptoms symptoms :diseases diseases :rules rules :kb kb)
      t)))
