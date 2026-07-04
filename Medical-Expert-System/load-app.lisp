(require :asdf)
;; Load system definition relative to this script
(asdf:load-asd (merge-pathnames "medical-expert-system.asd" *load-pathname*))
(asdf:load-system :medical-expert-system)

;; Run main entry point
(medical-expert-system:main)
