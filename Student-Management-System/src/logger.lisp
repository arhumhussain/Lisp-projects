(in-package :student-system.logger)

;;; ============================================================================
;;; Event Logging Utility
;;; ============================================================================

(defvar *log-file* #P"logs/app.log"
  "Path to the application log file.")

(defun get-formatted-timestamp ()
  "Returns the current date and time as a string formatted as YYYY-MM-DD HH:MM:SS."
  (multiple-value-bind (second minute hour date month year)
      (decode-universal-time (get-universal-time))
    (format nil "~4,'0D-~2,'0D-~2,'0D ~2,'0D:~2,'0D:~2,'0D"
            year month date hour minute second)))

(defun log-event (level format-control &rest format-arguments)
  "Appends an event log entry to the log file.
   LEVEL can be :info, :warning, or :error."
  (let ((timestamp (get-formatted-timestamp))
        (level-str (string-upcase (symbol-name level)))
        (message (apply #'format nil format-control format-arguments)))
    (handler-case
        (progn
          (ensure-directories-exist *log-file*)
          (with-open-file (stream *log-file*
                                   :direction :output
                                   :if-exists :append
                                   :if-does-not-exist :create)
            (format stream "[~A] [~A] ~A~%" timestamp level-str message)
            (finish-output stream)))
      (error (e)
        (format *error-output* "Logging error: Failed to write to log file ~A. Details: ~A~%" *log-file* e)))))
