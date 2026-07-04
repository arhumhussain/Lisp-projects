(in-package #:medical-expert-system-tests)

(deftest test-rule-matching ()
  (let* ((patient (med-system:make-patient :name "Test Patient" :age 30 :gender "Male"))
         (session (med-system:make-session :patient patient))
         (symptom1 (med-system:make-symptom :id "S01" :name "Fever" :severity 8))
         (symptom2 (med-system:make-symptom :id "S02" :name "Cough" :severity 3)))
    
    (med-system:session-add-symptom session symptom1)
    (med-system:session-add-symptom session symptom2)

    ;; Test symptom match with severity threshold
    (assert (med-system::evaluate-premise '(:symptom "S01" :min 5) session))
    (assert (not (med-system::evaluate-premise '(:symptom "S02" :min 5) session)))
    
    ;; Test AND operator
    (assert (med-system::evaluate-premise '(and (:symptom "S01" :min 5) (:symptom "S02" :min 1)) session))
    (assert (not (med-system::evaluate-premise '(and (:symptom "S01" :min 9) (:symptom "S02")) session)))

    ;; Test OR operator
    (assert (med-system::evaluate-premise '(or (:symptom "S01" :min 9) (:symptom "S02")) session))
    
    ;; Test NOT operator
    (assert (med-system::evaluate-premise '(not (:symptom "S03")) session))))
