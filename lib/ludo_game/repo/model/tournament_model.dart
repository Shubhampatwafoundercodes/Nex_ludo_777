class TournamentModel {
  final int id;
  final String title;
  final String type;
  final int players;
  final int maxPlayers;
  final String mode;
  final dynamic prizePool;
  final int entryFee;
  final int timer;
  final String timerDisplay;
  final int waitingTime;
  final String waitingTimeDisplay;
  final String status;
  final String? description;
  int secondsLeft;

  TournamentModel({
    required this.id,
    required this.title,
    required this.type,
    required this.players,
    required this.maxPlayers,
    required this.mode,
    required this.prizePool,
    required this.entryFee,
    required this.timer,
    required this.timerDisplay,
    required this.waitingTime,
    required this.waitingTimeDisplay,
    required this.status,
    this.description,
    required this.secondsLeft,
  });

  // UI Helper Getters
  String get idString => id.toString();
  int get joinedCount => players;
  int get winnersCount => 1;
  bool get isHot => entryFee == 3 || entryFee == 10;
  String get entryFeeLabel => entryFee == 0 ? 'Free' : entryFee.toString();
  String get prizePoolLabel {
    final prizeStr = prizePool.toString();
    if (entryFee == 0 && (prizeStr == '0' || prizeStr.toUpperCase() == 'FREE')) {
      return 'FREE';
    }
    return prizeStr;
  }

  factory TournamentModel.fromJson(Map<String, dynamic> json) {
    final fee = (json['entry_fee'] as num?)?.toInt() ?? 0;
    final timerVal = (json['timer'] as num?)?.toInt() ?? 60;

    return TournamentModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? 'TURBO',
      type: json['type']?.toString() ?? '2P',
      players: (json['players'] as num?)?.toInt() ?? 1,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 2,
      mode: json['mode']?.toString() ?? 'TURBO',
      prizePool: json['prize_pool'] ?? 'FREE',
      entryFee: fee,
      timer: timerVal,
      timerDisplay: json['timer_display']?.toString() ?? '00m 56s',
      waitingTime: (json['waiting_time'] as num?)?.toInt() ?? 30,
      waitingTimeDisplay: json['waiting_time_display']?.toString() ?? '00m 30s',
      status: json['status']?.toString() ?? 'upcoming',
      description: json['description']?.toString(),
      secondsLeft: timerVal,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'players': players,
    'max_players': maxPlayers,
    'mode': mode,
    'prize_pool': prizePool,
    'entry_fee': entryFee,
    'timer': timer,
    'timer_display': timerDisplay,
    'waiting_time': waitingTime,
    'waiting_time_display': waitingTimeDisplay,
    'status': status,
    'description': description,
  };
}
