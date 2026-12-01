import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// One headline stat (e.g. Goals) with its per-game rate.
class SportStat {
  const SportStat(this.label, this.value, this.icon);
  final String label;
  final int value;
  final IconData icon;
}

/// The player's season in one sport. Same shape for every sport so the
/// player card reads identically; only the sport-specific stats change.
class SportProfile {
  const SportProfile({
    required this.sport,
    this.group,
    this.season,
    this.rank = 0,
    this.ofPlayers = 0,
    this.last5 = const [],
    this.games = 0,
    this.wins = 0,
    this.seconds = 0,
    this.points = 0,
    this.statA,
    this.statB,
    this.comboLabel,
    this.comboRank,
    this.potd = 0,
    this.streak = '–',
  });

  final String sport;
  final String? group;
  final String? season;
  final int rank, ofPlayers;

  /// Team finishing place on each of the last 5 game days (oldest → newest).
  final List<int> last5;
  final int games, wins, seconds, points, potd;
  final SportStat? statA, statB;

  /// Name of the combined stat, e.g. "Goals + assists".
  final String? comboLabel;
  final int? comboRank;
  final String streak;

  bool get hasGames => games > 0;
  int get losses => games - wins - seconds;
  int get combo => (statA?.value ?? 0) + (statB?.value ?? 0);
  /// Per-game rate without trailing zeros: 0.75, 0.5, 2, 9.14.
  String perGame(int v) =>
      games == 0 ? '0' : (v / games).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

const sportProfiles = <SportProfile>[
  SportProfile(
    sport: 'Football',
    group: 'D5 Pickup & Play',
    season: 'Season 3',
    rank: 9,
    ofPlayers: 211,
    last5: [1, 3, 2, 1, 2],
    games: 4,
    wins: 2,
    seconds: 0,
    points: 8,
    statA: SportStat('Goals', 3, LucideIcons.goal),
    statB: SportStat('Assists', 2, LucideIcons.handshake),
    comboLabel: 'Goals + assists',
    comboRank: 4,
    potd: 0,
    streak: 'W1',
  ),
  SportProfile(
    sport: 'Padel',
    group: 'Padel Crew',
    season: 'Season 1',
    rank: 4,
    ofPlayers: 38,
    last5: [2, 1, 1, 3, 1],
    games: 9,
    wins: 6,
    seconds: 1,
    points: 21,
    statA: SportStat('Winners', 31, LucideIcons.swords),
    statB: SportStat('Aces', 9, LucideIcons.zap),
    comboLabel: 'Winners + aces',
    comboRank: 3,
    potd: 2,
    streak: 'W2',
  ),
  SportProfile(
    sport: 'Basketball',
    group: 'Rehab Hoops',
    season: 'Season 2',
    rank: 15,
    ofPlayers: 64,
    last5: [3, 2, 2, 1, 3],
    games: 7,
    wins: 2,
    seconds: 3,
    points: 12,
    statA: SportStat('Points scored', 64, LucideIcons.target),
    statB: SportStat('Assists', 18, LucideIcons.handshake),
    comboLabel: 'Points + assists',
    comboRank: 11,
    potd: 1,
    streak: 'L1',
  ),
  SportProfile(
    sport: 'Volleyball',
    group: 'Sahel Beach Volley',
    season: 'Summer 2026',
    rank: 7,
    ofPlayers: 40,
    last5: [1, 2, 3, 2, 1],
    games: 5,
    wins: 2,
    seconds: 2,
    points: 10,
    statA: SportStat('Kills', 22, LucideIcons.flame),
    statB: SportStat('Aces', 7, LucideIcons.zap),
    comboLabel: 'Kills + aces',
    comboRank: 5,
    potd: 1,
    streak: 'W1',
  ),
  SportProfile(sport: 'Spike'),
  SportProfile(sport: 'Baseball'),
];
