// ================================================================
// socket_events.dart — All Socket.IO event names
//
// ARCHITECTURE:
//   Client → Server: EMIT events
//   Server → Client: ON/LISTEN events
//
// FLOW:
//   1. createRoom / joinRoom → roomUpdated
//   2. setReady → roomUpdated
//   3. startGame (host) → gameStarted
//   4. rollDice → diceRolled → movePiece → pieceMoved
//   5. turnChanged → next player ka turn
//   6. gameOver → rankings
// ================================================================

class SocketEvents {
  SocketEvents._();

  // ── Connection ──
  static const String connect          = 'connect';
  static const String disconnect       = 'disconnect';
  static const String connectError     = 'connect_error';

  // ── Room: Client → Server ──
  static const String createRoom       = 'create_room';
  static const String joinRoom         = 'join_room';
  static const String leaveRoom        = 'leave_room';
  static const String setReady         = 'set_ready';
  static const String startGame        = 'start_game';

  // ── Room: Server → Client ──
  static const String roomCreated      = 'room_created';
  static const String roomJoined       = 'room_joined';
  static const String roomUpdated      = 'room_updated';   // player join/leave/ready
  static const String roomError        = 'room_error';
  static const String playerJoined     = 'player_joined';
  static const String playerLeft       = 'player_left';
  static const String playerDisconnected = 'player_disconnected';
  static const String playerReconnected  = 'player_reconnected';

  // ── Game: Client → Server ──
  static const String rollDice         = 'roll_dice';
  static const String movePiece        = 'move_piece';

  // ── Game: Server → Client ──
  static const String gameStarted      = 'game_started';   // full game state
  static const String diceRolled       = 'dice_rolled';    // who rolled, value
  static const String pieceMoved       = 'piece_moved';    // piece new position
  static const String pieceKilled      = 'piece_killed';   // kill event
  static const String turnChanged      = 'turn_changed';   // whose turn now
  static const String gameOver         = 'game_over';      // rankings
  static const String playerWon        = 'player_won';     // intermediate rank
  static const String noValidMoves     = 'no_valid_moves'; // skip turn

  // ── Chat (optional) ──
  static const String sendMessage      = 'send_message';
  static const String newMessage       = 'new_message';

  // ── Ping ──
  static const String ping             = 'ping';
  static const String pong             = 'pong';
}

// ── Error codes from server ──
class RoomErrorCode {
  static const String roomNotFound     = 'ROOM_NOT_FOUND';
  static const String roomFull         = 'ROOM_FULL';
  static const String gameAlreadyStarted = 'GAME_ALREADY_STARTED';
  static const String notYourTurn      = 'NOT_YOUR_TURN';
  static const String invalidMove      = 'INVALID_MOVE';
  static const String notHost          = 'NOT_HOST';
  static const String alreadyInRoom    = 'ALREADY_IN_ROOM';
}