;;; ============================================================================
;;; Application Loader Script
;;; ============================================================================

(require :asdf)

;; Load system definition relative to this file's location
(asdf:load-asd (merge-pathnames "student-system.asd" *load-pathname*))

;; Load the student-system
(asdf:load-system :student-system)

;; Run main entry point
(uiop:symbol-call :student-system.main :main)
