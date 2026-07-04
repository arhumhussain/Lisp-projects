(in-package #:medical-expert-system)

(defun trim-whitespace (string)
  "Trims leading and trailing whitespace from STRING."
  (string-trim '(#\Space #\Tab #\Newline #\Return) string))

(defun string-empty-p (string)
  "Checks if a string is empty or contains only whitespace."
  (or (null string)
      (string= "" (trim-whitespace string))))

(defun string-equal-ci (str1 str2)
  "Case-insensitive string comparison."
  (string-equal (trim-whitespace str1) (trim-whitespace str2)))

(defun generate-uuid ()
  "Generates a simple random pseudo-UUID/identifier string for sessions and patients."
  (format nil "~8,'0X-~4,'0X-~4,'0X-~4,'0X"
          (random #xFFFFFFFF)
          (random #xFFFF)
          (random #xFFFF)
          (random #xFFFF)))

(defun format-timestamp (&optional (universal-time (get-universal-time)))
  "Formats universal time into a human-readable string (YYYY-MM-DD HH:MM:SS)."
  (multiple-value-bind (second minute hour date month year day-of-week dst-p tz)
      (decode-universal-time universal-time)
    (declare (ignore day-of-week dst-p tz))
    (format nil "~D-~2,'0D-~2,'0D ~2,'0D:~2,'0D:~2,'0D"
            year month date hour minute second)))
