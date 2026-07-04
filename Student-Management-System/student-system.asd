(defsystem "student-system"
  :version "1.0.0"
  :author "Antigravity & User"
  :license "MIT"
  :description "A professional command-line Student Management System written in Common Lisp."
  :serial t
  :pathname "src"
  :components ((:file "packages")
               (:file "logger")
               (:file "utils")
               (:file "validation")
               (:file "student")
               (:file "database")
               (:file "file")
               (:file "menu")
               (:file "main"))
  :in-order-to ((test-op (test-op "student-system/tests"))))

(defsystem "student-system/tests"
  :description "Unit test suite for the Student Management System."
  :depends-on ("student-system")
  :serial t
  :pathname "tests"
  :components ((:file "tests"))
  :perform (test-op (op c)
                    (uiop:symbol-call :student-system.tests :run-tests)))
