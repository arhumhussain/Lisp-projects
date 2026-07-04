(in-package #:medical-expert-system)

(defun register-disease-definition (id name description &optional symptoms (kb *kb*))
  "Adds a disease definition to the knowledge base catalog."
  (let ((clean-id (validate-string id "Disease Definition ID"))
        (clean-name (validate-string name "Disease Definition Name"))
        (clean-desc (validate-string description "Disease Description")))
    (add-disease-to-kb (make-disease :id clean-id :name clean-name :description clean-desc :symptoms symptoms) kb)
    clean-id))

(defun find-disease-definition (id &optional (kb *kb*))
  "Finds a disease definition by ID."
  (gethash id (kb-diseases kb)))

(defun list-disease-definitions (&optional (kb *kb*))
  "Returns a list of all registered disease instances."
  (let ((diseases nil))
    (maphash (lambda (k v)
               (declare (ignore k))
               (push v diseases))
             (kb-diseases kb))
    (sort diseases #'string< :key #'disease-id)))
