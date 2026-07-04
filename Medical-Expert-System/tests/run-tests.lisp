(require :asdf)
;; Load system definition relative to this script
(asdf:load-asd (merge-pathnames "../medical-expert-system.asd" *load-pathname*))
(asdf:load-system :medical-expert-system)

;; Load test files relative to this script
(load (merge-pathnames "test-engine.lisp" *load-pathname*))
(load (merge-pathnames "test-rules.lisp" *load-pathname*))
(load (merge-pathnames "test-validation.lisp" *load-pathname*))
(load (merge-pathnames "test-ui.lisp" *load-pathname*))

;; Run tests
(medical-expert-system-tests:run-all-tests)
