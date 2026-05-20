class PuzzlePieceModel {
  const PuzzlePieceModel({
    required this.id,
    required this.correctRow,
    required this.correctCol,
    this.currentRow,
    this.currentCol,
    this.isPlaced = false,
    this.isLocked = false,
  });

  final String id;
  final int correctRow;
  final int correctCol;
  final int? currentRow;
  final int? currentCol;
  final bool isPlaced;
  final bool isLocked;

  PuzzlePieceModel copyWith({
    int? currentRow,
    int? currentCol,
    bool clearCurrentPosition = false,
    bool? isPlaced,
    bool? isLocked,
  }) {
    return PuzzlePieceModel(
      id: id,
      correctRow: correctRow,
      correctCol: correctCol,
      currentRow: clearCurrentPosition ? null : currentRow ?? this.currentRow,
      currentCol: clearCurrentPosition ? null : currentCol ?? this.currentCol,
      isPlaced: isPlaced ?? this.isPlaced,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}
