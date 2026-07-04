(in-package #:medical-expert-system)

(defconstant +min-certainty+ 0.0
  "The absolute minimum value for certainty factors.")

(defconstant +max-certainty+ 1.0
  "The absolute maximum value for certainty factors.")

(defconstant +min-severity+ 1
  "Minimum symptom severity rating.")

(defconstant +max-severity+ 10
  "Maximum symptom severity rating.")

(defconstant +min-patient-age+ 0
  "Minimum valid patient age.")

(defconstant +max-patient-age+ 150
  "Maximum valid patient age.")
