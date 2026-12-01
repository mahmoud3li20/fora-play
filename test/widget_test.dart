import 'package:flutter_test/flutter_test.dart';
import 'package:fora_play/core/widgets/layout.dart';
import 'package:fora_play/data/sport_profiles.dart';

void main() {
  group('SportProfile', () {
    final football = sportProfiles.firstWhere((p) => p.sport == 'Football');

    test('goals + assists combine into the combo stat', () {
      expect(football.statA!.value, 3);
      expect(football.statB!.value, 2);
      expect(football.combo, 5);
    });

    test('per-game rates drop trailing zeros', () {
      expect(football.perGame(3), '0.75'); // 3 / 4
      expect(football.perGame(2), '0.5'); // 2 / 4
      expect(football.perGame(8), '2'); // 8 / 4
      expect(football.perGame(football.combo), '1.25');
    });

    test('wins + seconds + losses add up to games played', () {
      for (final p in sportProfiles.where((p) => p.hasGames)) {
        expect(p.wins + p.seconds + p.losses, p.games, reason: p.sport);
        expect(p.last5.length, 5, reason: p.sport);
      }
    });

    test('every sport in Create game has a profile', () {
      expect(sportProfiles.map((p) => p.sport), SportIcon.sports);
    });

    test('sports without games show the empty state', () {
      final baseball = sportProfiles.firstWhere((p) => p.sport == 'Baseball');
      expect(baseball.hasGames, isFalse);
      expect(baseball.perGame(0), '0');
    });
  });
}
