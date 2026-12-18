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
  (let ((sums (compute-sums board)))
    (or (member (* 3 *player-one*) sums)
        (member (* 3 *player-two*) sums))))

(defun tie-p (board)
  (not (member 0 board)))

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
  (format t "~&~%"))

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
  (let ((target-triplet (find-if (lambda (triplet) (= target-sum (sum-triplet board triplet)))
                                 *triplets*)))
    (when target-triplet
      (find-if (lambda (element) (= (nth element board) 0)) target-triplet))))


(defun make-three-in-a-row (board)
  (let ((move (win-or-block board (* 2 *player-two*))))
    (when move
      (list move (format nil "~&Winning move at ~a." move)))))

(defun block-opponent-win (board)
  (let ((move (win-or-block board (* 2 *player-one*))))
    (when move
      (list move (format nil "~&Danger! move at ~a." move)))))

(defun take-random-position (board)
  (let ((move (+ 1 (random 9))))
    (cond ((= 0 (nth move board))
           (place-piece board *player-two* move)
           (list move "Picking random position."))
          (t
           (take-random-position board)))))

(defun human-move (board)
  (format t "~&It's ~a's turn." (convert-to-letter *player-one*))
  (print-board board)
  (let* ((move (read-legal-move *player-one* board))
         (updated-board (place-piece board *player-one* move))
         (winner (winner-p updated-board)))
    (cond (winner
           (print-board updated-board)
           (format t "~a wins!" (convert-to-letter (/ (first winner) 3))))
          ((tie-p updated-board)
           (print-board updated-board)
           (format t "It's a tie!"))
          (t
           (computer-move board)))))

(defun computer-move (board)
  (format t "~&It's ~a's turn." (convert-to-letter *player-two*))
  (print-board board)
  (let* ((move-and-strategy (choose-move board))
         (move (first move-and-strategy))
         (strategy (second move-and-strategy))
         (updated-board (place-piece board *player-two* move))
         (winner (winner-p updated-board)))
    (format t "~&My move: ~a~%" move)
    (format t "~&My strategy: ~a~%" strategy)
    (cond (winner
           (print-board updated-board)
           (format t "~a wins!" (convert-to-letter (/ (first winner) 3))))
          ((tie-p updated-board)
           (print-board updated-board)
           (format t "It's a tie!"))
          (t
           (human-move board)))))

(defun play-game-with-computer ()
  (reset-board)
  (if (y-or-n-p "Do you want to go first, human?")
      (human-move *board*)
      (computer-move *board*)))

;; making the computer "think" about strategy may imply adding concepts to the
;; code, like corners and sides
(defparameter *corners* '(1 3 7 9))
(defparameter *sides* '(1 2 3 4 6 7 8 9))

;; first, detect the squeeze strategy
;; but being certain that is on a diagonal
(defun diagonal-p (triplet)
  (every (lambda (item)
           (or (member item *corners*)
               (= 5 item)))
         triplet))

;; and checking that human is in the middle
(defun human-in-middle-p (board)
  (= (nth 5 board) *player-one*))

(defun side-empty-p (board)
  (find-empty-position board *sides*))

(defun find-empty-position (board search-area)
  (find-if (lambda (x) (= 0 (nth x board))) search-area))

(defun detect-squeeze (board target-sum)
  (let ((squeeze-p
          (find-if (lambda (triplet)
                     (and (= (sum-triplet board triplet) target-sum)
                          (diagonal-p triplet)
                          (not (human-in-middle-p board))
                          (side-empty-p board)))
                   *triplets*)))
    (when squeeze-p
      (find-empty-position board *sides*))))

(defparameter *squeeze* (list 'board 1 0 0 0 10 0 0 0 1))
;  X |   |
; -----------
;    | O |
; -----------
;    |   | X
;

(defun detect-two-on-one (board target-sum)
  (let ((two-on-one-p
          (find-if (lambda (triplet)
                       (and (= (sum-triplet board triplet) target-sum)
                            (diagonal-p triplet)
                            (human-in-middle-p board)
                            (side-empty-p board)))
                   *triplets*)))
    (when two-on-one-p
      (find-empty-position board *corners*))))
