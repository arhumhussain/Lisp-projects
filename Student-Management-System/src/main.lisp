(in-package :student-system.main)

;;; ============================================================================
;;; Main Application Entry Point
;;; ============================================================================

(defun main ()
  "Application entry point. Initiates the terminal loop and traps interrupts cleanly.

   Function Name: main
   Purpose: Start the Student Management System.
   Inputs: None
   Outputs: Starts CLI execution loop, handles termination signals, returns NIL."
  (student-system.logger:log-event :info "Application starting up.")
  (handler-case
      (progn
        (student-system.menu:run-menu-loop)
        (student-system.logger:log-event :info "Application shutting down cleanly."))
    #+sbcl
    (sb-sys:interactive-interrupt ()
      (student-system.logger:log-event :warning "Application interrupted by user (Ctrl+C).")
      (format t "~%[Interrupt] Program terminated by user. Goodbye!~%"))
    (error (e)
      (student-system.logger:log-event :error "Application crashed: ~A" e)
      (format t "~%[Fatal Error] Application exception occurred: ~A~%" e))))
