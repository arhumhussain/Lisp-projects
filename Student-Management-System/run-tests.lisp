;;; ============================================================================
;;; Test Runner Script
;;; ============================================================================

(require :asdf)

;; Load system definition relative to this file's location
(asdf:load-asd (merge-pathnames "student-system.asd" *load-pathname*))

;; Run the test suite
(asdf:test-system :student-system)
