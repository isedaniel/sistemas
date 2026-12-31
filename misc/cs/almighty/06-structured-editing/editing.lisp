
(defparameter *a-list* '(1 2 3 4 5))
*a-list*

(and (= (sum-triple board triple) target-sum)
     (diagonal-p triple))

;; with M-j, M-k I can rearrange the s-exp
(defun move (x y)
  (or (= 1 (+ x y))
      (= 2 x)
      (= 9 (* x y))))

(move 1 2)
 ; => NIL

;; I can rearrange arguments inside a s-exp with that too
(move 1 2)
(move 2 1)

;; thing is, you have to think "semantically" (? is that correct) instead of
;; just the mechanical process of cuting and pasting, etc.

;; tab can be used to navigate the sea of parentheses
(defun sum-of-square (x)
  (+ (* x x) (* x x)))
(sum-of-square 2)
 ; => 8 (4 bits, #x8, #o10, #b1000)
