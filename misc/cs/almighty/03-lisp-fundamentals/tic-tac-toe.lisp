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
