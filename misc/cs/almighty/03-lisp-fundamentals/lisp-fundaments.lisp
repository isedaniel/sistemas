;; to eval + print: SPC m e E

;; Global variable with defvar
(defvar *debug* t)
;; Can't redefine with defvar
(defvar *debug* nil)
*debug*                                 ; -> T
;; setf to redefine
(setf *debug* nil)
*debug*                                 ; -> NIL

;; defparameter can be re-set with defparameter
(defparameter *debug* t)
*debug*                                 ; -> T
(defparameter *debug* nil)
*debug*                                 ; -> NIl

;; Global set with defconstant cannot be changed
(defconstant +pi+ 3.14)
+pi+                                    ; => 3.14

;; define local variables with let
(let ((var 'inside))
  var)

;; define and reuse in let form with let*
(let* ((data 'data)
       (clean-data data))
  clean-data)

;; keywords: begin with :
:this-is-a-keyword

;; define functions in global-scope with defun
(defun cube (x)
  (* x x x))

(cube 3)
;; => 27

;; define local-scoped functions with flet and labels
(defun square-then-double (x)
  (flet ((square (y)
           (* y y)))
    (* 2 (square x))))
(square-then-double 3)
;; => 18

;; labels allow recursive local functions
(defun sum-of-squares (x y)
  (labels ((square (x) (* x x))
           (sum-them (x y) (+ (square x) (square y))))
    (sum-them x y)))

(sum-of-squares 1 2)

;; Parameters list are called lambda lists
;; parameters without options are required
;; optional parameters use &optional keyword
(defun fun-with-optional (a &optional b)
  (format nil "The values passed: ~a and ~a." a b))
(fun-with-optional 5)
;; => "The values passed: 5 and NIL."
(fun-with-optional 5 6)
;; => "The values passed: 5 and 6."

;; to set a default value
(defun fun-with-optional-and-default (a &optional (b 10))
  (format nil "The values passed are: ~a and ~a." a b))
(fun-with-optional-and-default 5)
;; "The values passed are: 5 and 10."
;;

;; optional parameter with supplied-predicate
(defun fun-with-optional-and-p (a &optional (b 10 b-supplied-p))
  (if b-supplied-p
      (format nil "The values passed are: ~a and ~a (passed)." a b)
      (format nil "The values passed are: ~a and ~a (default)." a b)))
(fun-with-optional-and-p 5)
;; => "The values passed are: 5 and 10 (default)."

(fun-with-optional-and-p 5 42)
;; => "The values passed are: 5 and 10 (default)."

;; optional and settable by user: &k
(defun fun-with-key (&key (a 1 a-supplied-p)
                          (b 1 b-supplied-p)
                          (c 1 c-supplied-p))
  (format nil "~a (~a) + ~a (~a) + ~a (~a) = ~a"
          a a-supplied-p
          b b-supplied-p
          c c-supplied-p
          (+ a b c)))
(fun-with-key :c 3 :b 2)

;; arbitratry arguments are supplied with &rest
(defun add (&rest args)
  (apply #'+ args))
(add 1 2 3)
;; => 6

;; A function return the last value
(defvar *a-var*)
(defun do-stuff ()
    (format nil "The value is ~a." (random 10)))
(do-stuff)

;; Early return with return-from
(defun early-return ()
  (let ((nums '(2 2 4 4 6 6 7 8 8)))
    (dolist (n nums)
      (when (oddp n)
        (return-from early-return (format nil "~a is not even." n))))))
(early-return)

;; Return multiple values with values
(defun multiple-return ()
  (values
   (+ 2 1)
   (* 2 7)
   (/ 200 25)))
(multiple-return)

;; Bind multiple values with multiple-value-bind
(defun multi-bind ()
  (multiple-value-bind (a b c) (multiple-return)
    (format nil "~a + ~a + ~a = ~a" a b c (+ a b c))))
(multi-bind)

;; Destructuring list with destructuring-bind
(defun destruct-list ()
  (destructuring-bind (a b c) '(1 2 4)
    (format nil "~a * ~a * ~a = ~a" a b c (* a b c))))
(destruct-list)

;; Variables are passed by value
(defvar *a-num* 5)
(defun add-5 (num)
  (setf num (+ num 5)))
(add-5 *a-num*)
*a-num*
;; => 5

;; But global variables can be setf inside a function
(defun setf-add-5 ()
  (setf *a-num* (+ *a-num* 5)))
(setf-add-5)
*a-num*
;; => 10

;; Functions are firstclass, can be passed with function
(defun square (x) (* x x))
(mapcar (function square) '(1 2 3 4 5))
;; => (1 4 9 16 25)

;; Or the equivalent reader macro #'
(mapcar #'square '(1 2 3 4 5))
 ; => (1 4 9 16 25)

;; funcall and apply take a function and apply it to the rest of the arguments
(funcall #'+ 1 2 3)
 ; => 6

(apply #'+ '(4 5 6))
 ; => 15

;; Anonymous functions can be created with lambda
(mapcar (lambda (x) (* x x x)) '(1 2 3 4 5))
 ; => (1 8 27 64 125)

;; List can be created with list and the elements
(list 1 2 3)
 ; => (1 2 3)

;; With quote and a list
(quote (1 2 3))
 ; => (1 2 3)

;; Or with the reader-macro '
'(1 2 3)
 ; => (1 2 3)

;; List are simply linked lists of cons cells
(cons 1 (cons 2 (cons 3 nil)))
 ; => (1 2 3)
;; cons cells have two parts: a car and a cdr
;; car contains data
;; and cdr contains either a cons or nil that terminate the branch
;; Common Lisp code is written using these very same cells
(quote (defun cube (x)
   (* x x x)))
 ; => (DEFUN CUBE (X) (* X X X))
;; The line between Code and Data does not exist in Common Lisp

;; length returns how many items are in the list
(length '(these are some list items))
 ; => 5

;; reverse reverse
(reverse '(is this list))
 ; => (LIST THIS IS)

;; first, second ... tenth get items in position
(second '(first second third))
 ; => SECOND

;; member searches for an item and return the item and the rest of the list
(member 'list '(this is list with items))
 ; => (LIST WITH ITEMS)

;; of course, nil if not found
(member 'list '(this has items))
 ; => NIL

;; nth returns the nth (note the zero index)
(nth 3 '(zero one two three))
 ; => THREE

;; position returns the position of the element
(position 'list '(this is yet another list with items))
 ; => 4

;; append appends
(append '(a list with items) '(and more items))
 ; => (A LIST WITH ITEMS AND MORE ITEMS)

;; list can have key/value elements
(defvar *list* '(:name 'Danilo :age 42))
 ; => *LIST*
*list*
 ; => (:NAME 'DANILO :AGE 42)

;; getf can get a valur
(getf *list* :name)
 ; => 'DANILO

;; getf and setf combined can set values
(setf (getf *list* :name) 'Noli)
(setf (getf *list* :age) 30)
*list*
 ; => (:NAME NOLI :AGE 30)

;; other data structures can be made from lists, for example, trees
(defparameter *tree* (quote (defun sum (x y) (+ x y))))
 ; => *TREE*
*TREE*
 ; => (DEFUN SUM (X Y) (+ X Y))
(car *tree*)
 ; => DEFUN
(cdr *tree*)
 ; => (SUM (X Y) (+ X Y))

;; copy-tree returns a copy
(copy-tree *TREE*)
 ; => (DEFUN SUM (X Y) (+ X Y))

;; subst returns a new tree with substitute leaves
(subst 'z 'y *tree*)
 ; => (DEFUN SUM (X Z) (+ X Z))

;; sublis can do the same but with multiple leaves
(sublis '((sum . substract)
          (+ . -)
          (x . a)
          (y . b))
        *tree*)
 ; => (DEFUN SUBSTRACT (A B) (- A B))

;; sublis take an asociation list (alist) or table. A list with nested list
(defparameter *en-to-ja-table* '((one . ichi)
                                 (two . ni)
                                 (three . san)))
 ; => *EN-TO-JA-TABLE*

;; in an alist the car is the key and the cdr the value
;; alist can be searched by key with assoc
(assoc 'two *en-to-ja-table*)
 ; => (TWO . NI)
;; or by value with rassoc
(rassoc 'san *en-to-ja-table*)
 ; => (THREE . SAN)

;; a regular list can be used instead of dotted list
(defparameter *en-to-ja-list* '((one ichi)
                                (two ni)
                                (three san)))
 ; => *EN-TO-JA-LIST*
;; but it needs cadr to get the value
(cadr (assoc 'one *en-to-ja-list*))
 ; => ICH

;; list can be treated as sets with adjoin
(adjoin 'three '(one two three))
 ; => (ONE TWO THREE)
(adjoin 'four '(one two three))
 ; => (FOUR ONE TWO THREE)

;; set contents can be compared with intersection
(defparameter *a-set* '(one two three four five))
 ; => *A-SET*
(defparameter *another-set* '(three two one zero))
 ; => *ANOTHER-SET*
(intersection *a-set* *another-set*)
 ; => (ONE TWO THREE)

;; we have union
(union *a-set* *another-set*)
 ; => (FIVE FOUR THREE TWO ONE ZERO)

;; difference: elements in first that are not in last
(set-difference *a-set* *another-set*)
 ; => (FIVE FOUR)
(set-difference *another-set* *a-set*)
 ; => (ZERO)

;; subsetp: t if first is subset of last
(subsetp '(one two three) *a-set*)
 ; => T
(subsetp *a-set* '(one two three))
 ; => NIL

;; setf can be used to modify values in lists
(defvar *some-alist* '((A . 1) (B . 2) (C . 3)))
 ; => *SOME-ALIST*
*some-alist*
 ; => ((A 1) (B 2) (C 3))

;; comparison operators for numbers are the usual, except for the inequality
(= 1 1)
 ; => T
(/= 1 1)
 ; => NIL
(> 199 180)
 ; => T
(>= 155 155)
 ; => T
(< 7 19)
 ; => T
(<= 77 777)
 ; => T

;; for symbols, list, other objects, eq, eql, equal or equalp are used
;; each test equality at different degree
(defparameter *deez-nums* '(1 2 3 4 5))
 ; => *DEEZ-NUMS*
(defparameter *your-nums* '(1 2 3 4 5))
 ; => *YOUR-NUMS*
(defparameter *da-nums* '(one two three four five))
 ; => *DA-NUMS*

(eq *deez-nums* *your-nums*)
 ; => NIL, two different lists
(eq *deez-nums* *deez-nums*)
 ; => T
(eq 'one 'one)
 ; => T, symbols are reused from same package
(eq '(1 2 3) '(1 2 3))
 ; => NIL, but not two lists
(eq "hello" "hello")
 ; => NIL, as expected

;; eql is the same as eq, but if arguments are CHAR or NUM values are compared
(eql #\a #\a)
 ; => T

;; equal test structural similarity
(equal '(1 2 3) '(1 2 3))
 ; => T
(equal "hello" "hello")
 ; => T

;; equalp is lenient, good for case-insensitive testing
(equalp "hello" "HELLO")
 ; => T
;; and across number types
(equalp 1 1.0)
 ; => T

(defun fun-with-cond (n)
  (cond
    ((eq n 1) (print "n is one."))
    ((eq n 2) (print "n is two."))
    (t (format nil "n is something (~a)." n))))

(fun-with-cond 1)
(fun-with-cond 2)
(fun-with-cond 3)

(defun check-case (this)
  (case this
    (:NOTHING "this is nothing.")
    (:SOMETHING "this is something.")
    (otherwise "this is something else.")))

(check-case :NOTHING)
(check-case :SOMETHING)
(check-case :ANYTHING)

;; ITERATION

;; mapping: apply a function to every element of a set
(defun square (x)
  (* x x))
 ; => SQUARE

(mapcar #'square '(1 2 3 4 5))
 ; => (1 4 9 16 25)

(map 'list #'square '(2 4 8 16))
 ; => (4 16 64 256)

(map 'string #'char-upcase "common lisp")
 ; => "COMMON LISP"

;; reduce: apply a function to convert a set of elements in one element

;; the function needs two arguments
(defun sum (x y) (+ x y))

(reduce #'sum (mapcar #'square '(1 2 3 4 5)))
 ; => 55 (6 bits, #x37, #o67, #b110111)
 ;

;; filter: keep elements that comply requirement
(defun greater-than-10-p (e) (> e 10))

(mapcar (lambda (x) (* x x)) '(2 4 8 16 32))
 ; => (4 16 64 256 1024)

(remove-if-not #'greater-than-10-p '(4 16 64 256 1024))
 ; => (16 64 256 1024)
 ;

(defparameter *dangerous-animals* '(lion tiger polar-bear))

(defun safe-animal-p (animal)
  (not (member animal *dangerous-animals*)))

(defparameter *safe-animals*
  (remove-if-not #'safe-animal-p '(lion tiger dog polar-bear cat)))
*safe-animals*
 ; => (DOG CAT)

;; repeat with dotimes
(dotimes (i 5)
  (if (= i 4)
      (format t "~&Finally 4.")
      (format t "~&~a" i)))
; 0
; 1
; 2
; 3
; Finally 4. => NIL

(dolist (el '(lion tiger dog polar-bear))
  (format t "~&~a." el))
; LION.
; TIGER.
; DOG.
; POLAR-BEAR. => NIL

;; dolist has an &optional result-form argument that is returned at the end
;; it's commonly used for returning values at the end
(defun my-reverse (lst)
  (let ((result nil))
    (dolist (item lst result)
      (push item result))))
(my-reverse '(one two three four))
 ; => (FOUR THREE TWO ONE)

;; iteration by looping
(loop :for item :in '(one two three) :do (print item))
; ONE
; TWO
; THREE  => NIL

;; predicate iterators like every
(defun is-odd (n) (/= 0 (mod n 2)))

(every #'is-odd '(1 2 3 4 5))
 ; => NIL

(every #'is-odd '(1 3 5))
 ; => T

;; also, some
(some #'is-odd '(2 2 4 4 8 8 17))
 ; => T

;; also the not version of every
(notevery #'is-odd '(1 2 3))
 ; => T

;; and notany
(notany #'is-odd '(2 4 8))
 ; => T

;; I/O
;; print send data to STD OUTPUT but also returns
(print "hello, world")
; "hello, world"  => "hello, world"

;; it is useful for debugging
(defun factorial (x)
  (labels ((%factorial (y)
             (cond ((< y 0) nil)
                   ((= y 0) 1)
                   (t (print (* y (%factorial (- y 1))))))))
    (%factorial x)))

(factorial 5)

; 1
; 2
; 6
; 24
; 120  => 120 (7 bits, #x78, #o170, #b1111000)
; I see all the progression until it returns the solution

(defparameter *alist* '((:micah male 40 married japan)
                        (:takae female 35 married japan)
                        (:mom female 71 married america)
                        (:papa male 75 married america)))

(loop :for row :in *alist*
      :do (format t "~&~a: ~a~%" (first row) (rest row)))
; MICAH: (MALE 40 MARRIED JAPAN)
; TAKAE: (FEMALE 35 MARRIED JAPAN)
; MOM: (FEMALE 71 MARRIED AMERICA)
; PAPA: (MALE 75 MARRIED AMERICA)
;  => NIL
