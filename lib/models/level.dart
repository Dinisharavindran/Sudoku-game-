class Level {
  final List<List<int>> maze;
  final int startRow;
  final int startCol;
  final int goalRow;
  final int goalCol;

  Level({
    required this.maze,
    required this.startRow,
    required this.startCol,
    required this.goalRow,
    required this.goalCol,
  });
}