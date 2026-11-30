import 'package:flutter_test/flutter_test.dart';
import 'package:veil_circle/data/repositories/social_repository.dart';
import 'package:veil_circle/data/services/social_backend_service.dart';
import 'package:veil_circle/domain/models/app_snapshot.dart';
import 'package:veil_circle/domain/models/circle_thread.dart';
import 'package:veil_circle/domain/models/mystery_drop.dart';
import 'package:veil_circle/domain/models/reel_item.dart';

class _InMemoryStorageService implements SocialStorageService {
  AppSnapshot? savedSnapshot;
  String url = '';
  String anonKey = '';

  @override
  Future<void> clearSnapshot() async {
    savedSnapshot = null;
  }

  @override
  Future<AppSnapshot?> loadSnapshot() async => savedSnapshot;

  @override
  Future<({String anonKey, String url})> loadSupabaseCredentials() async =>
      (url: url, anonKey: anonKey);

  @override
  Future<void> saveSnapshot(AppSnapshot snapshot) async {
    savedSnapshot = snapshot;
  }

  @override
  Future<void> saveSupabaseCredentials(String url, String anonKey) async {
    this.url = url;
    this.anonKey = anonKey;
  }
}

class _NoopCloudService implements CloudBackendService {
  @override
  String? get activeProjectUrl => null;

  @override
  bool get isConfigured => false;

  @override
  Future<List<CircleThread>> fetchRemoteCircles() async => <CircleThread>[];

  @override
  Future<List<MysteryDrop>> fetchRemoteDrops() async => <MysteryDrop>[];

  @override
  Future<List<ReelItem>> fetchRemoteReels() async => <ReelItem>[];

  @override
  Future<bool> initialize({
    required String url,
    required String anonKey,
  }) async =>
      false;

  @override
  Future<void> postReelComment(String reelId, ReelComment comment) async {}

  @override
  Future<void> publishDrop(MysteryDrop drop) async {}

  @override
  Future<void> publishReel(ReelItem reel) async {}

  @override
  Future<void> recordDropReaction(String dropId, String emoji) async {}

  @override
  Future<void> recordDropUnlock(String dropId, String via) async {}

  @override
  Future<void> sendWhisper(String circleId, WhisperMessage message) async {}

  @override
  Future<BackendAuthResult> signIn({
    required String email,
    required String password,
  }) async =>
      const BackendAuthResult(success: false);

  @override
  Future<void> signOut() async {}

  @override
  Future<BackendAuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async =>
      const BackendAuthResult(success: false);

  @override
  Future<void> toggleReelLike(String reelId, bool liked) async {}
}

void main() {
  late _InMemoryStorageService storage;
  late SocialRepository repository;

  setUp(() async {
    storage = _InMemoryStorageService();
    repository = SocialRepository(
      storageService: storage,
      cloudService: _NoopCloudService(),
    );
    await repository.initialize();
    await repository.enterDemoMode(
      displayName: 'Test User',
      username: 'tester',
    );
  });

  group('SocialRepository Demo Mode flows', () {
    test('clue guess increments wrongGuesses on miss and unlocks on match',
        () async {
      final startAura = repository.currentUser.auraPoints;

      final wrong = await repository.attemptClueGuess(
        dropId: 'drop_1',
        optionIndex: 2,
      );
      expect(wrong.unlocked, isFalse);
      expect(
        repository.drops.firstWhere((d) => d.id == 'drop_1').wrongGuesses,
        equals(1),
      );

      final right = await repository.attemptClueGuess(
        dropId: 'drop_1',
        optionIndex: 0,
      );
      expect(right.unlocked, isTrue);
      expect(
        repository.drops.firstWhere((d) => d.id == 'drop_1').isUnlocked,
        isTrue,
      );
      expect(repository.currentUser.auraPoints, equals(startAura + 35));
    });

    test('mutual reaction threshold unlocks drop_3 automatically', () async {
      final unlocked = await repository.reactToDrop(
        dropId: 'drop_3',
        emoji: '🔥',
      );
      expect(unlocked, isTrue);
      expect(
        repository.drops.firstWhere((d) => d.id == 'drop_3').isUnlocked,
        isTrue,
      );
    });

    test('creating drop increments streak and prepends to feed', () async {
      final oldStreak = repository.currentUser.streakCount;
      final oldCount = repository.drops.length;

      final created = await repository.createMysteryDrop(
        teaserPrompt: 'Guess the midnight dessert!',
        revealedCaption: 'Hot gulab jamun at 1 AM!',
        clueHint: 'Sweet & syrupy',
        clueOptions: const <String>['Gulab Jamun', 'Pizza', 'Tacos'],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.frostedBlur,
        unlockRule: UnlockRule.guessClue,
        themePreset: DropThemePreset.goldHour,
        isAnonymous: true,
        circleId: 'c_midnight',
        sceneTag: '1:05 AM • Kitchen',
      );

      expect(repository.drops.length, equals(oldCount + 1));
      expect(repository.drops.first.id, equals(created.id));
      expect(repository.currentUser.streakCount, equals(oldStreak + 1));
    });

    test('creating reel, toggling spoiler, and commenting updates state',
        () async {
      final reel = await repository.createReel(
        title: 'Rooftop Beat Drop',
        caption: 'Recorded live in one take',
        audioTrack: 'Night Synth',
        circleTag: 'Creator Lab',
        themePreset: DropThemePreset.cyberViolet,
        hasMysterySpoiler: true,
        spoilerPrompt: 'Tap to see who joined on guitar!',
      );

      expect(reel.isCurrentlyVeiled, isTrue);
      await repository.unveilReelSpoiler(reel.id);
      await repository.addReelComment(reelId: reel.id, text: 'Fire vibe!');

      final updated = repository.reels.firstWhere((r) => r.id == reel.id);
      expect(updated.isCurrentlyVeiled, isFalse);
      expect(updated.commentsCount, equals(1));
      expect(updated.comments.single.text, equals('Fire vibe!'));
    });

    test('revealing and sending masked whispers works in circles', () async {
      await repository.revealWhisper(circleId: 'c_midnight', messageId: 'w_2');
      final circle = repository.circles.firstWhere((c) => c.id == 'c_midnight');
      final revealed = circle.messages.firstWhere((m) => m.id == 'w_2');
      expect(revealed.shouldObscure, isFalse);

      await repository.sendWhisper(
        circleId: 'c_midnight',
        text: 'Meet at 10 PM!',
        isMasked: true,
      );
      final updatedCircle =
          repository.circles.firstWhere((c) => c.id == 'c_midnight');
      expect(updatedCircle.messages.last.isMasked, isTrue);
      expect(updatedCircle.messages.last.shouldObscure, isTrue);
    });

    test('timed View-Once drop burns after timer and Ghost Mode toggles',
        () async {
      final timed = await repository.createMysteryDrop(
        teaserPrompt: '5s secret snap',
        revealedCaption: 'Caught on camera!',
        clueHint: '',
        clueOptions: const <String>[],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.frostedBlur,
        unlockRule: UnlockRule.instantCircle,
        themePreset: DropThemePreset.midnightNeon,
        isAnonymous: false,
        circleId: 'c_midnight',
        sceneTag: '5s Snap',
        filterPreset: SnapFilterPreset.cyberNeon,
        stickerBadge: '💣',
        overlayCaption: 'Blink & Miss!',
        selfDestructSeconds: 5,
      );

      expect(timed.isTimedSnap, isTrue);
      expect(timed.isBurned, isFalse);

      await repository.burnTimedDrop(timed.id);
      final burned = repository.drops.firstWhere((d) => d.id == timed.id);
      expect(burned.isBurned, isTrue);
      expect(burned.isUnlocked, isTrue);

      final beforeGhost = repository.currentUser.isGhostMode;
      await repository.toggleGhostMode();
      expect(repository.currentUser.isGhostMode, equals(!beforeGhost));
    });
  });
}
