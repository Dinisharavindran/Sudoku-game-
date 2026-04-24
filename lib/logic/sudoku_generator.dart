import 'dart:math';

class SudokuGenerator {
  static const int size = 9;

  // 🎯 Generate full puzzle
  Map<String, List<List<int>>> generate(String difficulty) {
    List<List<int>> board =
        List.generate(size, (_) => List.filled(size, 0));

    fillBoard(board);

    List<List<int>> solution =
        board.map((row) => [...row]).toList();

    removeNumbers(board, difficulty);

    return {
      "puzzle": board,
      "solution": solution,
    };
  }

  // 🔥 BACKTRACKING
  bool fillBoard(List<List<int>> board) {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (board[row][col] == 0) {
          List<int> numbers = List.generate(9, (i) => i + 1);
          numbers.shuffle();

          for (int num in numbers) {
            if (isSafe(board, row, col, num)) {
              board[row][col] = num;

              if (fillBoard(board)) return true;

              board[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  // ✅ CHECK VALID
  bool isSafe(List<List<int>> board, int row, int col, int num) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == num || board[i][col] == num) {
        return false;
      }
    }

    int startRow = row - row % 3;
    int startCol = col - col % 3;

    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[startRow + i][startCol + j] == num) {
          return false;
        }
      }
    }

    return true;
  }

  // 🧩 REMOVE NUMBERS BASED ON DIFFICULTY
  void removeNumbers(List<List<int>> board, String difficulty) {
    int removeCount;

    if (difficulty == "easy") {
      removeCount = 35;
    } else if (difficulty == "medium") {
      removeCount = 45;
    } else {
      removeCount = 55;
    }

    Random rand = Random();

    while (removeCount > 0) {
      int row = rand.nextInt(9);
      int col = rand.nextInt(9);

      if (board[row][col] != 0) {
        board[row][col] = 0;
        removeCount--;
      }
    }
  }
}