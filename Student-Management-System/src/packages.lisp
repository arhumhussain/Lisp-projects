(defpackage :student-system.logger
  (:use :cl)
  (:export :log-event
           :*log-file*))

(defpackage :student-system.utils
  (:use :cl)
  (:export :prompt-read
           :prompt-read-number
           :prompt-read-float
           :string-trim-whitespace
           :string-empty-p))

(defpackage :student-system.validation
  (:use :cl)
  (:export :valid-name-p
           :valid-age-p
           :valid-semester-p
           :valid-cgpa-p
           :valid-email-p))

(defpackage :student-system.student
  (:use :cl)
  (:export :student
           :student-id
           :student-name
           :student-age
           :student-department
           :student-semester
           :student-cgpa
           :student-email
           :make-student
           :print-student-details))

(defpackage :student-system.database
  (:use :cl)
  (:export :*database*
           :add-student
           :delete-student
           :update-student
           :search-student-by-id
           :search-students-by-name
           :list-all-students
           :sort-students-by
           :filter-students-by
           :calculate-average-cgpa
           :clear-database))

(defpackage :student-system.file
  (:use :cl)
  (:export :save-database-to-file
           :load-database-from-file))

(defpackage :student-system.menu
  (:use :cl)
  (:export :run-menu-loop))

(defpackage :student-system.main
  (:use :cl)
  (:export :main))
