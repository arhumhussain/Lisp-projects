(in-package #:medical-expert-system)

(defun display-main-menu-options ()
  "Presents the top-level main menu dashboard options."
  (print-header "Medical Expert System Dashboard")
  (format t "Please select an operation:~%")
  (let ((options '("Run Patient Diagnostic Session"
                   "View Loaded Knowledge Base Catalog"
                   "Reload Knowledge Base DB files from Disk"
                   "Save Current Knowledge Base to Disk"
                   "Configure System Settings"
                   "Exit System")))
    (prompt-read-choice "Select menu operation" options)))

(defun configure-settings-screen ()
  "Settings interface screen to modify certainty factor thresholds."
  (print-header "System Configurations")
  (format t "Current certainty factor threshold: ~A~%" *default-certainty-threshold*)
  (format t "Current database directory       : ~A~%" *db-directory*)
  (format t "Current application log file     : ~A~%~%" *log-file-path*)
  (let ((choice (prompt-read-choice "Modify settings?"
                                     '("Change Certainty Threshold"
                                       "Back to Main Menu"))))
    (when (= choice 0)
      (let ((new-val (prompt-read-range "Enter new threshold (0.0 to 1.0)" 0.0 1.0)))
        (configure-system :threshold new-val)
        (print-alert "Threshold updated successfully." :type :success)))))

(defun start-ui ()
  "Launches the top-level main navigation loop."
  ;; Auto-load database on startup
  (log-info "Auto-initializing Knowledge base data...")
  (load-system-knowledge-base)
  
  (loop
     (clear-screen)
     (let ((action (display-main-menu-options)))
       (case action
         (0 (run-diagnosis-session-screen))
         (1 (display-knowledge-catalog)
            (prompt-read-string-optional "Press Enter to return to main menu"))
         (2 (if (load-system-knowledge-base)
                (print-alert "Knowledge base database reloaded successfully." :type :success)
                (print-alert "Reload operation failed." :type :error))
            (prompt-read-string-optional "Press Enter to return to main menu"))
         (3 (if (save-system-knowledge-base)
                (print-alert "Knowledge base successfully written to disk." :type :success)
                (print-alert "Save operation failed." :type :error))
            (prompt-read-string-optional "Press Enter to return to main menu"))
         (4 (configure-settings-screen)
            (prompt-read-string-optional "Press Enter to return to main menu"))
         (5 (log-info "System shutting down gracefully. Goodbye.")
            (return t))))))
