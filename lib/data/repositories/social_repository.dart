import 'package:flutter/foundation.dart';

import '../../domain/models/app_snapshot.dart';
import '../../domain/models/circle_thread.dart';
import '../../domain/models/mystery_drop.dart';
import '../../domain/models/reel_item.dart';
import '../../domain/models/user_profile.dart';
import '../services/local_demo_service.dart';
import '../services/social_backend_service.dart';

/// Result returned when attempting to guess a Mystery Drop's clue.
class GuessAttemptResult {
  const GuessAttemptResult({
    required this.unlocked,
    required this.message,
    this.auraEarned = 0,
  });

  final bool unlocked;
  final String message;
  final int auraEarned;
}

/// Single source of truth for VeilCircle's drops, reels, circles, streaks,
/// and authentication state across Demo Mode and Supabase Cloud Sync.
class SocialRepository extends ChangeNotifier {
  SocialRepository({
    required SocialStorageService storageService,
    required CloudBackendService cloudService,
  })  : _storageService = storageService,
        _cloudService = cloudService;

  final SocialStorageService _storageService;
  final CloudBackendService _cloudService;

  AppSnapshot _snapshot = DemoSeedFactory.createInitialSnapshot();
  bool _isInitialized = false;
  bool _isCloudConnected = false;
  String _supabaseUrl = '';
  String _supabaseAnonKey = '';

  bool get isInitialized => _isInitialized;
  bool get isCloudConnected => _isCloudConnected;
  String get supabaseUrl => _supabaseUrl;
  String get supabaseAnonKey => _supabaseAnonKey;
  AppSnapshot get snapshot => _snapshot;

  bool get isAuthenticated => _snapshot.isAuthenticated;
  bool get isDemoMode => _snapshot.isDemoMode;
  UserProfile get currentUser => _snapshot.currentUser;
  List<UserProfile> get friends => _snapshot.friends;
  List<MysteryDrop> get drops => _snapshot.drops;
  List<ReelItem> get reels => _snapshot.reels;
  List<CircleThread> get circles => _snapshot.circles;

  int get pendingVeilsCount =>
      _snapshot.drops.where((d) => !d.isUnlocked).length;

  Future<void> initialize() async {
    final saved = await _storageService.loadSnapshot();
    if (saved != null) {
      _snapshot = saved;
    } else {
      _snapshot = DemoSeedFactory.createInitialSnapshot(isAuthenticated: false);
    }

    final creds = await _storageService.loadSupabaseCredentials();
    _supabaseUrl = creds.url;
    _supabaseAnonKey = creds.anonKey;
    if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
      _isCloudConnected = await _cloudService.initialize(
        url: _supabaseUrl,
        anonKey: _supabaseAnonKey,
      );
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> enterDemoMode({
    String displayName = 'Aryan Mehta',
    String username = 'aryan_vibes',
    String avatarEmoji = '🕶️',
  }) async {
    final cleanName =
        displayName.trim().isEmpty ? 'Aryan Mehta' : displayName.trim();
    final cleanHandle = username.trim().isEmpty
        ? 'aryan_vibes'
        : username.trim().toLowerCase().replaceAll(' ', '_');

    _snapshot = DemoSeedFactory.createInitialSnapshot(
      isAuthenticated: true,
      displayName: cleanName,
      username: cleanHandle,
      avatarEmoji: avatarEmoji,
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<BackendAuthResult> configureSupabase({
    required String url,
    required String anonKey,
  }) async {
    await _storageService.saveSupabaseCredentials(url, anonKey);
    _supabaseUrl = url.trim();
    _supabaseAnonKey = anonKey.trim();

    final ok = await _cloudService.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
    _isCloudConnected = ok;
    notifyListeners();

    if (!ok) {
      return const BackendAuthResult(
        success: false,
        message: 'Enter a valid https://*.supabase.co URL and anon key.',
      );
    }
    return const BackendAuthResult(
      success: true,
      message: 'Supabase connected! You can now sign in or sync drops.',
    );
  }

  Future<BackendAuthResult> signInWithSupabase({
    required String email,
    required String password,
  }) async {
    final result = await _cloudService.signIn(email: email, password: password);
    if (!result.success) return result;

    final updatedUser = _snapshot.currentUser.copyWith(
      id: result.userId ?? _snapshot.currentUser.id,
      displayName: result.displayName ?? _snapshot.currentUser.displayName,
      username: result.username ?? _snapshot.currentUser.username,
    );
    _snapshot = _snapshot.copyWith(
      isAuthenticated: true,
      isDemoMode: false,
      currentUser: updatedUser,
    );

    final remoteDrops = await _cloudService.fetchRemoteDrops();
    final remoteReels = await _cloudService.fetchRemoteReels();
    if (remoteDrops.isNotEmpty) {
      _snapshot = _snapshot.copyWith(drops: remoteDrops);
    }
    if (remoteReels.isNotEmpty) {
      _snapshot = _snapshot.copyWith(reels: remoteReels);
    }

    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
    return result;
  }

  Future<BackendAuthResult> signUpWithSupabase({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final result = await _cloudService.signUp(
      email: email,
      password: password,
      displayName: displayName,
      username: username,
    );
    if (!result.success) return result;

    final updatedUser = _snapshot.currentUser.copyWith(
      id: result.userId ?? _snapshot.currentUser.id,
      displayName: displayName.trim(),
      username: username.trim().toLowerCase(),
    );
    _snapshot = _snapshot.copyWith(
      isAuthenticated: true,
      isDemoMode: false,
      currentUser: updatedUser,
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
    return result;
  }

  Future<void> signOut() async {
    await _cloudService.signOut();
    _snapshot = _snapshot.copyWith(isAuthenticated: false);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    _snapshot = DemoSeedFactory.createInitialSnapshot(
      isAuthenticated: true,
      displayName: _snapshot.currentUser.displayName,
      username: _snapshot.currentUser.username,
      avatarEmoji: _snapshot.currentUser.avatarEmoji,
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<GuessAttemptResult> attemptClueGuess({
    required String dropId,
    required int optionIndex,
  }) async {
    final index = _snapshot.drops.indexWhere((d) => d.id == dropId);
    if (index < 0) {
      return const GuessAttemptResult(
        unlocked: false,
        message: 'Drop not found.',
      );
    }

    final drop = _snapshot.drops[index];
    if (drop.isUnlocked) {
      return const GuessAttemptResult(
        unlocked: true,
        message: 'Already unveiled!',
      );
    }

    if (drop.isGuessCorrect(optionIndex)) {
      const auraBonus = 35;
      final updatedDrop = drop.copyWith(isUnlocked: true);
      final updatedDrops = List<MysteryDrop>.from(_snapshot.drops);
      updatedDrops[index] = updatedDrop;

      final updatedUser = _snapshot.currentUser.copyWith(
        auraPoints: _snapshot.currentUser.auraPoints + auraBonus,
        dropsUnveiled: _snapshot.currentUser.dropsUnveiled + 1,
      );

      _snapshot = _snapshot.copyWith(
        drops: updatedDrops,
        currentUser: updatedUser,
      );
      await _storageService.saveSnapshot(_snapshot);
      await _cloudService.recordDropUnlock(dropId, 'guess');
      notifyListeners();

      return const GuessAttemptResult(
        unlocked: true,
        message: 'Spot on! Mystery unveiled +35 Aura ✨',
        auraEarned: auraBonus,
      );
    }

    final updatedDrop = drop.copyWith(wrongGuesses: drop.wrongGuesses + 1);
    final updatedDrops = List<MysteryDrop>.from(_snapshot.drops);
    updatedDrops[index] = updatedDrop;
    _snapshot = _snapshot.copyWith(drops: updatedDrops);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();

    return const GuessAttemptResult(
      unlocked: false,
      message: 'Close, but not quite! Try another clue or check the hint.',
    );
  }

  Future<bool> reactToDrop({
    required String dropId,
    required String emoji,
  }) async {
    final index = _snapshot.drops.indexWhere((d) => d.id == dropId);
    if (index < 0) return false;

    final drop = _snapshot.drops[index];
    final previousReaction = drop.userReaction;
    final counts = Map<String, int>.from(drop.reactionCounts);

    if (previousReaction != null && counts.containsKey(previousReaction)) {
      counts[previousReaction] = (counts[previousReaction]! - 1).clamp(0, 999);
    }
    counts[emoji] = (counts[emoji] ?? 0) + 1;

    final newReactionTotal = previousReaction == null
        ? drop.currentReactions + 1
        : drop.currentReactions;

    final shouldUnlock = !drop.isUnlocked &&
        (drop.unlockRule == UnlockRule.instantCircle ||
            (drop.unlockRule == UnlockRule.mutualReactions &&
                newReactionTotal >= drop.requiredReactions));

    final updatedDrop = drop.copyWith(
      reactionCounts: counts,
      userReaction: emoji,
      currentReactions: newReactionTotal,
      isUnlocked: drop.isUnlocked || shouldUnlock,
    );

    final updatedDrops = List<MysteryDrop>.from(_snapshot.drops);
    updatedDrops[index] = updatedDrop;

    var updatedUser = _snapshot.currentUser;
    if (shouldUnlock) {
      updatedUser = updatedUser.copyWith(
        auraPoints: updatedUser.auraPoints + 25,
        dropsUnveiled: updatedUser.dropsUnveiled + 1,
      );
      await _cloudService.recordDropUnlock(dropId, 'reaction');
    } else if (previousReaction == null) {
      updatedUser = updatedUser.copyWith(
        auraPoints: updatedUser.auraPoints + 5,
      );
    }

    _snapshot = _snapshot.copyWith(
      drops: updatedDrops,
      currentUser: updatedUser,
    );
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.recordDropReaction(dropId, emoji);
    notifyListeners();
    return shouldUnlock;
  }

  Future<void> unlockInstantDrop(String dropId) async {
    final index = _snapshot.drops.indexWhere((d) => d.id == dropId);
    if (index < 0) return;
    final drop = _snapshot.drops[index];
    if (drop.isUnlocked) return;

    final updatedDrops = List<MysteryDrop>.from(_snapshot.drops);
    updatedDrops[index] = drop.copyWith(isUnlocked: true);
    _snapshot = _snapshot.copyWith(
      drops: updatedDrops,
      currentUser: _snapshot.currentUser.copyWith(
        auraPoints: _snapshot.currentUser.auraPoints + 15,
        dropsUnveiled: _snapshot.currentUser.dropsUnveiled + 1,
      ),
    );
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.recordDropUnlock(dropId, 'instant');
    notifyListeners();
  }

  Future<void> burnTimedDrop(String dropId) async {
    final index = _snapshot.drops.indexWhere((d) => d.id == dropId);
    if (index < 0) return;
    final drop = _snapshot.drops[index];
    if (drop.isBurned) return;

    final updatedDrops = List<MysteryDrop>.from(_snapshot.drops);
    updatedDrops[index] = drop.copyWith(isBurned: true, isUnlocked: true);
    _snapshot = _snapshot.copyWith(drops: updatedDrops);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> toggleGhostMode() async {
    final nextGhost = !_snapshot.currentUser.isGhostMode;
    _snapshot = _snapshot.copyWith(
      currentUser: _snapshot.currentUser.copyWith(isGhostMode: nextGhost),
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<MysteryDrop> createMysteryDrop({
    required String teaserPrompt,
    required String revealedCaption,
    required String clueHint,
    required List<String> clueOptions,
    required int correctOptionIndex,
    required VeilStyle veilStyle,
    required UnlockRule unlockRule,
    required DropThemePreset themePreset,
    required bool isAnonymous,
    required String circleId,
    required String sceneTag,
    String? localImagePath,
    SnapFilterPreset filterPreset = SnapFilterPreset.normal,
    String? stickerBadge,
    String? overlayCaption,
    int? selfDestructSeconds,
  }) async {
    final now = DateTime.now();
    final circle = _snapshot.circles.firstWhere(
      (c) => c.id == circleId,
      orElse: () => _snapshot.circles.first,
    );

    final newDrop = MysteryDrop(
      id: 'drop_${now.millisecondsSinceEpoch}',
      authorId: _snapshot.currentUser.id,
      authorName: _snapshot.currentUser.displayName,
      authorHandle: '@${_snapshot.currentUser.username}',
      authorEmoji: _snapshot.currentUser.avatarEmoji,
      circleId: circle.id,
      circleName: circle.name,
      isAnonymous: isAnonymous,
      teaserPrompt: teaserPrompt.trim(),
      revealedCaption: revealedCaption.trim(),
      clueHint: clueHint.trim(),
      clueOptions: clueOptions,
      correctOptionIndex: correctOptionIndex,
      veilStyle: veilStyle,
      unlockRule: unlockRule,
      themePreset: themePreset,
      requiredReactions: unlockRule == UnlockRule.mutualReactions ? 2 : 1,
      currentReactions: 0,
      isUnlocked: false,
      authorStreak: _snapshot.currentUser.streakCount + 1,
      reactionCounts: const <String, int>{},
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
      sceneTag: sceneTag.trim().isEmpty ? 'Just Dropped' : sceneTag.trim(),
      localImagePath: localImagePath,
      filterPreset: filterPreset,
      stickerBadge: stickerBadge,
      overlayCaption: overlayCaption?.trim().isEmpty == true
          ? null
          : overlayCaption?.trim(),
      selfDestructSeconds: selfDestructSeconds,
    );

    final updatedDrops = <MysteryDrop>[newDrop, ..._snapshot.drops];
    final updatedUser = _snapshot.currentUser.copyWith(
      streakCount: _snapshot.currentUser.streakCount + 1,
      auraPoints: _snapshot.currentUser.auraPoints + 40,
      secretsShared: _snapshot.currentUser.secretsShared + 1,
    );

    _snapshot = _snapshot.copyWith(
      drops: updatedDrops,
      currentUser: updatedUser,
    );
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.publishDrop(newDrop);
    notifyListeners();
    return newDrop;
  }

  Future<ReelItem> createReel({
    required String title,
    required String caption,
    required String audioTrack,
    required String circleTag,
    required DropThemePreset themePreset,
    required bool hasMysterySpoiler,
    required String spoilerPrompt,
    String? localImagePath,
  }) async {
    final now = DateTime.now();
    final newReel = ReelItem(
      id: 'reel_${now.millisecondsSinceEpoch}',
      creatorId: _snapshot.currentUser.id,
      creatorName: _snapshot.currentUser.displayName,
      creatorHandle: '@${_snapshot.currentUser.username}',
      creatorEmoji: _snapshot.currentUser.avatarEmoji,
      circleTag: circleTag.trim().isEmpty ? 'My Circle' : circleTag.trim(),
      title: title.trim(),
      caption: caption.trim(),
      audioTrack: audioTrack.trim().isEmpty
          ? 'Original Sound • ${_snapshot.currentUser.displayName}'
          : audioTrack.trim(),
      durationSeconds: 18,
      themePreset: themePreset,
      likesCount: 1,
      commentsCount: 0,
      sharesCount: 0,
      createdAt: now,
      localImagePath: localImagePath,
      isLiked: true,
      hasMysterySpoiler: hasMysterySpoiler,
      spoilerPrompt: spoilerPrompt.trim().isEmpty
          ? 'Tap to unveil the hidden twist!'
          : spoilerPrompt.trim(),
    );

    final updatedReels = <ReelItem>[newReel, ..._snapshot.reels];
    final updatedUser = _snapshot.currentUser.copyWith(
      auraPoints: _snapshot.currentUser.auraPoints + 30,
    );

    _snapshot = _snapshot.copyWith(
      reels: updatedReels,
      currentUser: updatedUser,
    );
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.publishReel(newReel);
    notifyListeners();
    return newReel;
  }

  Future<void> toggleReelLike(String reelId, {bool forceLike = false}) async {
    final index = _snapshot.reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _snapshot.reels[index];
    final nextLiked = forceLike ? true : !reel.isLiked;
    if (nextLiked == reel.isLiked) return;

    final updatedReel = reel.copyWith(
      isLiked: nextLiked,
      likesCount: (reel.likesCount + (nextLiked ? 1 : -1)).clamp(0, 999999),
    );
    final updatedReels = List<ReelItem>.from(_snapshot.reels);
    updatedReels[index] = updatedReel;
    _snapshot = _snapshot.copyWith(reels: updatedReels);
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.toggleReelLike(reelId, nextLiked);
    notifyListeners();
  }

  Future<void> toggleReelSave(String reelId) async {
    final index = _snapshot.reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _snapshot.reels[index];
    final updatedReels = List<ReelItem>.from(_snapshot.reels);
    updatedReels[index] = reel.copyWith(isSaved: !reel.isSaved);
    _snapshot = _snapshot.copyWith(reels: updatedReels);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> toggleFollowReelCreator(String reelId) async {
    final index = _snapshot.reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _snapshot.reels[index];
    final updatedReels = List<ReelItem>.from(_snapshot.reels);
    updatedReels[index] =
        reel.copyWith(isFollowingCreator: !reel.isFollowingCreator);
    _snapshot = _snapshot.copyWith(reels: updatedReels);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> unveilReelSpoiler(String reelId) async {
    final index = _snapshot.reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _snapshot.reels[index];
    if (reel.isSpoilerRevealed) return;

    final updatedReels = List<ReelItem>.from(_snapshot.reels);
    updatedReels[index] = reel.copyWith(isSpoilerRevealed: true);
    _snapshot = _snapshot.copyWith(
      reels: updatedReels,
      currentUser: _snapshot.currentUser.copyWith(
        auraPoints: _snapshot.currentUser.auraPoints + 10,
      ),
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> addReelComment({
    required String reelId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _snapshot.reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _snapshot.reels[index];
    final comment = ReelComment(
      id: 'rc_${DateTime.now().millisecondsSinceEpoch}',
      authorName: _snapshot.currentUser.displayName,
      authorHandle: '@${_snapshot.currentUser.username}',
      authorEmoji: _snapshot.currentUser.avatarEmoji,
      text: trimmed,
      createdAt: DateTime.now(),
    );

    final updatedReels = List<ReelItem>.from(_snapshot.reels);
    updatedReels[index] = reel.copyWith(
      comments: <ReelComment>[...reel.comments, comment],
      commentsCount: reel.commentsCount + 1,
    );
    _snapshot = _snapshot.copyWith(reels: updatedReels);
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.postReelComment(reelId, comment);
    notifyListeners();
  }

  Future<void> revealWhisper({
    required String circleId,
    required String messageId,
  }) async {
    final circleIndex = _snapshot.circles.indexWhere((c) => c.id == circleId);
    if (circleIndex < 0) return;
    final circle = _snapshot.circles[circleIndex];
    final updatedMessages = circle.messages.map((m) {
      if (m.id == messageId) {
        return m.copyWith(isRevealed: true);
      }
      return m;
    }).toList();

    final updatedCircles = List<CircleThread>.from(_snapshot.circles);
    updatedCircles[circleIndex] = circle.copyWith(messages: updatedMessages);
    _snapshot = _snapshot.copyWith(circles: updatedCircles);
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> sendWhisper({
    required String circleId,
    required String text,
    bool isMasked = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final circleIndex = _snapshot.circles.indexWhere((c) => c.id == circleId);
    if (circleIndex < 0) return;
    final circle = _snapshot.circles[circleIndex];

    final message = WhisperMessage(
      id: 'w_${DateTime.now().millisecondsSinceEpoch}',
      senderId: _snapshot.currentUser.id,
      senderName: _snapshot.currentUser.displayName,
      senderEmoji: _snapshot.currentUser.avatarEmoji,
      text: trimmed,
      createdAt: DateTime.now(),
      isMasked: isMasked,
      isRevealed: !isMasked,
      isMine: true,
    );

    final updatedCircles = List<CircleThread>.from(_snapshot.circles);
    updatedCircles[circleIndex] = circle.copyWith(
      messages: <WhisperMessage>[...circle.messages, message],
      lastActivity: DateTime.now(),
      streakDays: circle.streakDays,
    );

    _snapshot = _snapshot.copyWith(
      circles: updatedCircles,
      currentUser: _snapshot.currentUser.copyWith(
        auraPoints: _snapshot.currentUser.auraPoints + 5,
      ),
    );
    await _storageService.saveSnapshot(_snapshot);
    await _cloudService.sendWhisper(circleId, message);
    notifyListeners();
  }

  Future<void> updateMoodBadge(String badge) async {
    final clean = badge.trim();
    if (clean.isEmpty) return;
    _snapshot = _snapshot.copyWith(
      currentUser: _snapshot.currentUser.copyWith(moodBadge: clean),
    );
    await _storageService.saveSnapshot(_snapshot);
    notifyListeners();
  }
}
