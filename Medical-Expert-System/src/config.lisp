(in-package #:medical-expert-system)

(defparameter *db-directory*
  (asdf:system-relative-pathname :medical-expert-system "data/")
  "Directory where database files (diseases, symptoms, rules) are located.")

(defparameter *log-file-path*
  (asdf:system-relative-pathname :medical-expert-system "logs/application.log")
  "Absolute path to the system log file.")

(defparameter *default-certainty-threshold* 0.3
  "The minimum certainty factor threshold (0.0 to 1.0) required to consider a diagnosis viable.")

(defparameter *rules-file-path*
  (merge-pathnames "rules.db" *db-directory*)
  "Path to the rules database file.")

(defparameter *diseases-file-path*
  (merge-pathnames "diseases.db" *db-directory*)
  "Path to the diseases database file.")

(defparameter *symptoms-file-path*
  (merge-pathnames "symptoms.db" *db-directory*)
  "Path to the symptoms database file.")

(defun configure-system (&key db-dir log-path threshold)
  "Allows dynamic reconfiguration of critical system parameters at runtime."
  (when db-dir
    (setf *db-directory* (pathname db-dir)
          *rules-file-path* (merge-pathnames "rules.db" *db-directory*)
          *diseases-file-path* (merge-pathnames "diseases.db" *db-directory*)
          *symptoms-file-path* (merge-pathnames "symptoms.db" *db-directory*)))
  (when log-path
    (setf *log-file-path* (pathname log-path)))
  (when threshold
    (setf *default-certainty-threshold* (max 0.0 (min 1.0 threshold))))
  t)
