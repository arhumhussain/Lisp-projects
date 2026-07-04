(in-package #:medical-expert-system)

(defun write-log (level message args)
  "Appends a formatted log message with level to console and log file."
  (let ((formatted (format nil "[~A] ~A - ~A~%"
                           level
                           (format-timestamp)
                           (apply #'format nil message args))))
    ;; Write to standard output
    (write-string formatted *standard-output*)
    (force-output *standard-output*)
    ;; Write to log file if path is configured
    (when *log-file-path*
      (handler-case
          (progn
            (ensure-directories-exist *log-file-path*)
            (with-open-file (stream *log-file-path*
                                    :direction :output
                                    :if-exists :append
                                    :if-does-not-exist :create)
              (write-string formatted stream)))
        (error (c)
          (format *error-output* "Failed to write log to file (~A): ~A~%" *log-file-path* c))))))

(defun log-info (message &rest args)
  "Log an informational message."
  (write-log "INFO" message args))

(defun log-warn (message &rest args)
  "Log a warning message."
  (write-log "WARN" message args))

(defun log-error (message &rest args)
  "Log an error message."
  (write-log "ERROR" message args))
