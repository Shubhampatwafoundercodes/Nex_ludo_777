enum PlayerColor { red, green, yellow , blue}
enum PlayerType { human, bot }
enum GameMode { offline, online }



/// Represents different types of board cells
enum CellType {
  empty,
  homeArea,
  homePath,
  movementPath,
  startingPosition,
  safeSquare,
  commonStop,
  homeStop,
  arrowPoint,
}

/// Represents different home areas on the board
enum HomeArea { red, green, blue, yellow }

/// Represents different path types
enum PathType { movement, homePath, starting }

/// Game phase offline game using for dice move and turn
enum GamePhase {
  waitingForDice,
  diceRolling,
  selectingPiece,
  movingPiece,
  turnChange,
  gameOver,
}