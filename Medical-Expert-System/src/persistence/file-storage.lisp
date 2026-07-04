(in-package #:medical-expert-system)

(defun read-sexp-file (filepath)
  "Reads a single Lisp S-expression from the specified file."
  (handler-case
      (with-open-file (stream filepath :direction :input :if-does-not-exist :error)
        (read stream))
    (error (c)
      (error 'database-error :message (format nil "Failed to read database file ~A: ~A" filepath c)))))

(defun write-sexp-file (filepath data)
  "Writes an S-expression representation of data to a file."
  (handler-case
      (progn
        (ensure-directories-exist filepath)
        (with-open-file (stream filepath
                                :direction :output
                                :if-exists :supersede
                                :if-does-not-exist :create)
          ;; Format output cleanly with newlines and indentation
          (let ((*print-pretty* t))
            (write data :stream stream))
          t))
    (error (c)
      (error 'database-error :message (format nil "Failed to write database file ~A: ~A" filepath c)))))
