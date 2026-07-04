(in-package #:medical-expert-system)

(defun start-system ()
  "Bootstraps the medical expert system under runtime exception shields."
  (with-exception-handling
    (start-ui)))

(defun main ()
  "Primary command-line and load-time entry point."
  (start-system))
