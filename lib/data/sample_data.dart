/// SAMPLE DATA ONLY.
///
/// This prototype is a UI flow; nothing here comes from the real Fora
/// backend. All names are made-up sample people and the avatars are
/// illustrated characters, never real users' photos.
library;

class Person {
  const Person(this.name, this.initials, {this.avatar, this.short});

  final String name;
  final String initials;

  /// Avatar asset number (1–15) or null to fall back to initials.
  final int? avatar;
  final String? short;

  String? get avatarAsset =>
      avatar == null ? null : 'assets/avatars/avatar_${avatar!.toString().padLeft(2, '0')}.png';
}

abstract final class People {
  // Each person keeps the same face on every screen, and no two people on
  // the same screen share one.
  static const me = Person('Omar Khaled', 'OK', avatar: 6);
  static const ahmedSamir = Person('Ahmed Samir', 'AS', avatar: 1, short: 'Ahmed S.');
  static const ziad = Person('Ziad Emad', 'ZE', avatar: 7);
  static const mk = Person('Mahmoud Kamel', 'MK', avatar: 4);
  static const oe = Person('Omar Essam', 'OE', avatar: 3);
  static const hm = Person('Hany Maher', 'HM', avatar: 11);
  static const hossam = Person('Hossam Nabil', 'HN', avatar: 8);
  static const karim = Person('Karim Fawzy', 'KF', avatar: 15);
  static const mostafa = Person('Mostafa Adel', 'MA', avatar: 11);
  static const youssefH = Person('Youssef Hany', 'YH', avatar: 3);
  static const salma = Person('Salma Tarek', 'ST', avatar: 12);
  static const ali = Person('Ali Hassan', 'AH', avatar: 14);
  static const seif = Person('Seif Magdy', 'SM', avatar: 4);
  static const nour = Person('Nour Ehab', 'NE', avatar: 5);
  static const aya = Person('Aya Kamal', 'AK', avatar: 2);
  static const amira = Person('Amira Tarek', 'AT', avatar: 9);
  static const farida = Person('Farida Mounir', 'FM', avatar: 10);
  static const omarT = Person('Omar Tamer', 'OT', avatar: 4);
  static const yasmin = Person('Yasmin Sherif', 'YS', avatar: 5);
  static const adel = Person('Adel Abdo', 'AA', avatar: 11);
  static const lina = Person('Lina Gamal', 'LG', avatar: 13);

  // Season leaderboard
  static const marwan = Person('Marwan W.', 'MW', avatar: 4);
  static const hamdy = Person('Hamdy L.', 'HL', avatar: 8);
  static const khater = Person('Khater', 'KH', avatar: 11);
  static const sherif = Person('Sherif S.', 'SS', avatar: 7);
  static const ahmedSabry = Person('Ahmed Sabry', 'AB', avatar: 14);
  static const youssefM = Person('Youssef M.', 'YM', avatar: 3);
  static const omarF = Person('Omar F.', 'OF', avatar: 15);

  // Groups use initials, not faces.
  static const groupD5 = Person('D5 Pickup & Play', 'PP');
  static const groupPadel = Person('Padel Crew', 'PC');
}

enum PayStatus { paid, unpaid }

class PlayerEntry {
  const PlayerEntry(this.person, this.note, this.status, {this.isMe = false});
  final Person person;
  final String note;
  final PayStatus status;
  final bool isMe;
}

const confirmedPlayers = <PlayerEntry>[
  PlayerEntry(People.me, 'Member · joined first', PayStatus.unpaid, isMe: true),
  PlayerEntry(People.ahmedSamir, 'Member · #1 in standings', PayStatus.paid),
  PlayerEntry(People.hossam, 'Member', PayStatus.paid),
  PlayerEntry(People.karim, 'Member · #4 in standings', PayStatus.paid),
  PlayerEntry(People.mostafa, 'Guest of Karim', PayStatus.unpaid),
  PlayerEntry(People.ziad, 'Drop-in · first game', PayStatus.paid),
  PlayerEntry(People.youssefH, 'Member', PayStatus.paid),
  PlayerEntry(People.salma, 'Drop-in', PayStatus.unpaid),
  PlayerEntry(People.ali, 'Member', PayStatus.paid),
];

const waitlist = <Person>[People.seif, People.nour];

class TeamData {
  const TeamData(this.name, this.strength, this.players, {required this.place});
  final String name;
  /// Team strength, 0–100.
  final int strength;
  final List<Person> players;

  /// Final position on the game-day table (1 = winners).
  final int place;
  bool get winner => place == 1;
}

const teams = <TeamData>[
  TeamData('Navy', 74, [People.aya, People.amira, People.farida, People.omarT, People.yasmin], place: 2),
  TeamData('White', 76, [People.ahmedSamir, People.adel, People.me, People.hossam, People.lina], place: 1),
  TeamData('Blue', 73, [People.karim, People.ziad, People.youssefH, People.salma, People.ali], place: 3),
];

class MatchData {
  const MatchData(this.title, this.home, this.homeScore, this.away, this.awayScore, this.events,
      {this.live = false});
  final String title;
  final String home;
  final int homeScore;
  final String away;
  final int awayScore;
  final String events;
  final bool live;
}

const matches = <MatchData>[
  MatchData('Match 4 · Now', 'Blue', 0, 'White', 1, "Ahmed S. 12'  ·  Assist: Adel A.", live: true),
  MatchData('Match 3', 'Blue', 1, 'Navy', 2, 'Farida M. ×2  ·  Karim F.'),
  MatchData('Match 2', 'Navy', 1, 'White', 3, 'Ahmed S. ×2, Omar K.  ·  Assists: Adel A., Lina G.'),
  MatchData('Match 1', 'White', 1, 'Blue', 0, 'Hossam N.  ·  Assist: Omar K.'),
];

class LeaderRow {
  const LeaderRow(this.rank, this.person, this.detail, this.points, {required this.up});
  final int rank;
  final Person person;
  final String detail;
  final int points;
  final bool up;
}

const leaderboard = <LeaderRow>[
  LeaderRow(4, People.khater, '6 games · 4 wins', 12, up: true),
  LeaderRow(5, People.sherif, '5 games · 3 wins', 12, up: false),
  LeaderRow(6, People.ahmedSabry, '6 games · 3 wins · 1 POTD', 11, up: true),
  LeaderRow(7, People.youssefM, '4 games · 3 wins', 10, up: false),
  LeaderRow(8, People.omarF, '5 games · 2 wins', 9, up: false),
];

/// Players joined to the sample games (avatar stacks).
const gameStack = <Person>[People.ahmedSamir, People.mk, People.oe, People.ziad];
