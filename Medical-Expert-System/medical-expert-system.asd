(asdf:defsystem #:medical-expert-system
  :description "A rule-based Medical Expert System in Common Lisp"
  :author "Arhum Hussain [EMAIL_ADDRESS]"
  :license "MIT"
  :version "0.1.0"
  :serial t
  :pathname "src"
  :components
  ((:file "package")
   (:file "config")
   (:module "utils"
    :components
    ((:file "constants")
     (:file "helpers")
     (:file "logger")
     (:file "validation")))
   (:module "exceptions"
    :components
    ((:file "conditions")
     (:file "handlers")))
   (:module "core"
    :components
    ((:file "patient")
     (:file "symptom")
     (:file "disease")
     (:file "diagnosis")
     (:file "session")))
   (:module "knowledge"
    :components
    ((:file "symptoms")
     (:file "diseases")
     (:file "rules")
     (:file "knowledge-base")))
   (:module "engine"
    :components
    ((:file "matcher")
     (:file "scorer")
     (:file "explanation")
     (:file "inference-engine")))
   (:module "persistence"
    :components
    ((:file "file-storage")
     (:file "loader")
     (:file "saver")))
   (:module "ui"
    :components
    ((:file "ui-utils")
     (:file "input")
     (:file "output")
     (:file "screens")
     (:file "menu")))
   (:file "main")))
