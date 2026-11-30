import 'package:flutter_test/flutter_test.dart';
import 'package:veil_circle/core/utils/time_formatter.dart';
import 'package:veil_circle/data/services/local_demo_service.dart';
import 'package:veil_circle/domain/models/app_snapshot.dart';
import 'package:veil_circle/domain/models/mystery_drop.dart';

void main() {
  group('MysteryDrop domain model', () {
    test('masks anonymous author identity until drop is unlocked', () {
      final now = DateTime.now();
      final drop = MysteryDrop(
        id: 'd1',
        authorId: 'u1',
        authorName: 'Meera',
        authorHandle: '@meera.snap',
        authorEmoji: '🌸',
        circleId: 'c1',
        circleName: 'College Squad',
        isAnonymous: true,
        teaserPrompt: 'Secret confession!',
        revealedCaption: 'Got selected for the film!',
        clueHint: 'Carries a sketchbook',
        clueOptions: const <String>['Kabir', 'Meera'],
        correctOptionIndex: 1,
        veilStyle: VeilStyle.confessionMask,
        unlockRule: UnlockRule.guessClue,
        themePreset: DropThemePreset.midnightNeon,
        requiredReactions: 3,
        currentReactions: 1,
        isUnlocked: false,
        authorStreak: 12,
        reactionCounts: const <String, int>{'🔥': 2},
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
      );

      expect(drop.visibleAuthorName, equals('Secret Circle Member'));
      expect(drop.visibleAuthorHandle, equals('@masked_friend'));
      expect(drop.visibleAuthorEmoji, equals('🎭'));
      expect(drop.isGuessCorrect(0), isFalse);
      expect(drop.isGuessCorrect(1), isTrue);

      final unveiled = drop.copyWith(isUnlocked: true);
      expect(unveiled.visibleAuthorName, equals('Meera'));
      expect(unveiled.visibleAuthorHandle, equals('@meera.snap'));
      expect(unveiled.visibleAuthorEmoji, equals('🌸'));
      expect(unveiled.unlockProgress, equals(1.0));
    });

    test('serializes and restores full AppSnapshot cleanly', () {
      final snapshot = DemoSeedFactory.createInitialSnapshot(
        isAuthenticated: true,
        displayName: 'Zoya',
        username: 'zoya_raw',
      );
      final json = snapshot.toJson();
      final restored = AppSnapshot.fromJson(json);

      expect(restored.isAuthenticated, isTrue);
      expect(restored.currentUser.displayName, equals('Zoya'));
      expect(restored.drops.length, equals(snapshot.drops.length));
      expect(restored.reels.length, equals(snapshot.reels.length));
      expect(restored.circles.length, equals(snapshot.circles.length));
    });
  });

  group('TimeFormatter', () {
    test('formats compact counts and relative expiry times', () {
      final base = DateTime(2026, 11, 30, 12, 0);
      expect(TimeFormatter.compactCount(428), equals('428'));
      expect(TimeFormatter.compactCount(1500), equals('1.5K'));
      expect(TimeFormatter.compactCount(2400000), equals('2.4M'));

      expect(
        TimeFormatter.timeAgo(base.subtract(const Duration(minutes: 15)), now: base),
        equals('15m ago'),
      );
      expect(
        TimeFormatter.expiresInLabel(
          base.add(const Duration(hours: 5, minutes: 20)),
          now: base,
        ),
        equals('5h 20m left'),
      );
    });
  });
}
