(defvar *board*)

(defun reset-board ()
  (setf *board* (list 'board
                     0 0 0
                     0 0 0
                     0 0 0)))

(defparameter *player-one* 1)
(defparameter *player-two* 10)

(defun place-piece (board piece position)
  (setf (nth position board) piece)
  board)

;; triplets: the winning positions
(defparameter *triplets* '((1 2 3) (4 5 6) (7 8 9)
                           (1 4 7) (2 5 8) (3 6 9)
                           (1 5 9) (3 5 7)))

(defun sum-triplet (board triplet)
  (+ (nth (first triplet) board)
     (nth (second triplet) board)
     (nth (third triplet) board)))

(defun compute-sums (board)
  (mapcar (lambda (triplet) (sum-triplet board triplet)) *triplets*))

(reset-board)
(place-piece *board* *player-one* 1)
(place-piece *board* *player-two* 2)
(place-piece *board* *player-one* 5)
(place-piece *board* *player-two* 9)
(place-piece *board* *player-one* 7)
(place-piece *board* *player-two* 3)
(place-piece *board* *player-one* 4)

(compute-sums *board*)

(defun winner-p (board)
  (let ((sums (compute-sums *board*)))
    (or (member (* 3 *player-one*) sums)
        (member (* 3 *player-two*) sums))))

(defun tie-p (board)
  (not (member 0 *board*)))

(winner-p *board*)
(tie-p *board*)

(defun convert-to-letter (piece)
  (ecase piece
    (0 " ")
    (1 "X")
    (10 "O")))

(defun opponent (piece)
  (if (= piece 10) 1 10))

(defun print-row (x y z)
  (format t "~& ~a | ~a | ~a ~%" (convert-to-letter x) (convert-to-letter y) (convert-to-letter z)))

(defun print-board (board)
  (format t "~&")
  (print-row (nth 1 board) (nth 2 board) (nth 3 board))
  (format t "-----------")
  (print-row (nth 4 board) (nth 5 board) (nth 6 board))
  (format t "-----------")
  (print-row (nth 7 board) (nth 8 board) (nth 9 board))
  (format t "-----------")
  (format t "~&~%"))

(print-board *board*)

(defun read-legal-move (piece board)
  (let ((move (read)))
    (cond ((not (integerp move))
           (format t "~&Moves must be a number between 1-9. Your move: ~a~%" move)
           (print-board *board*)
           (read-legal-move piece board))
          ((not (and (>= move 1) (<= move 9)))
           (format t "~&Choose a space between 1 and 9. Your move: ~a" move)
           (print-board *board*)
           (read-legal-move piece board))
          ((/= (nth move board) 0)
           (format t "~&Choose an empty space.")
           (print-board *board*)
           (read-legal-move piece board))
          (t move))))

(defun move (piece board)
  (format t "~&It's ~a turn.~%" (convert-to-letter piece))
  (print-board board)
  (let* ((move (read-legal-move piece board))
         (updated-board (place-piece board piece move))
         (winner (winner-p updated-board)))
    (cond (winner (format t "~&~a wins!" (convert-to-letter (/ (first winner) 3))))
          ((tie-p updated-board) (format t "~&It's a tie!"))
          (t (move (opponent piece) board)))))

(defun play-game ()
  (reset-board)
  (print "X goes first.")
  (move *player-one* *board*))

;; a function that calls other functions to express the decision making of the
;; ai player
(defun choose-move (board)
  (or (make-three-in-a-row board)
      (block-opponent-win board)
      (take-random-position board)))

;; we got the testing board
(defparameter *test-board* '(board
                             10 1 0
                             10 1 0
                              0 0 0))

;; and the objective for the ai is, first, diagnose, this is, find the triplets
;; that are equal to 20. Those are the winning positions.
;; This uses a new function call that we have not seen yet: find-if
(find-if (lambda (triplet) (= 20 (sum-triplet *test-board* triplet))) *triplets*)

;; find-if takes a predicate function and returns the first value in a sequence
;; that evaluates to t.
(defun win-or-block (board target-sum)
  (let ((target-triplet (find-if (lambda (triplet) (= target-sum (sum-triplet *test-board* triplet))
                                   *triplets*)))
    (when target-triplet
      (find-if (lambda (element) (= (nth element board) 0) target-triplet))))))

(win-or-block *test-board* 2)
