# Rule Format

Rules are defined as Lisp S-expressions or JSON representations.

## Example (S-Expression)

```lisp
(defparameter *rules*
  '((:id 1
     :premise (and "fever" "cough")
     :conclusion "Common Cold"
     :cf 0.7)))
```
