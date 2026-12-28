
(defun factorial (n)
  (if (= 0 n)
      1
      (* n (factorial (- n 1)))))

(factorial 4)

(trace factorial)

(factorial 10)
