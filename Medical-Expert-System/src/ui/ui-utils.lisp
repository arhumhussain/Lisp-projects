(in-package #:medical-expert-system)

(defun print-horizontal-rule (&optional (char #\=) (length 60))
  "Prints a line of CHAR of length."
  (format t "~A~%" (make-string length :initial-element char))
  (force-output))

(defun print-header (title)
  "Prints a formatted block header for terminal screens."
  (print-horizontal-rule)
  (format t "      ~A~%" (string-upcase title))
  (print-horizontal-rule)
  (force-output))

(defun print-alert (message &key (type :info))
  "Prints a categorized alert message (info, warning, success)."
  (let ((prefix (case type
                  (:warning "[WARNING] ")
                  (:error "[ERROR] ")
                  (:success "[SUCCESS] ")
                  (t "[INFO] "))))
    (format t "~A~A~%" prefix message)
    (force-output)))

(defun clear-screen ()
  "Clears the terminal screen."
  (format t "~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%~%")
  (force-output))

