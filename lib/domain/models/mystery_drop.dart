import 'package:flutter/material.dart';

/// Visual obfuscation style applied before a snap or confession is revealed.
enum VeilStyle {
  frostedBlur,
  pixelVeil,
  noirSilhouette,
  confessionMask;

  String get label => switch (this) {
        VeilStyle.frostedBlur => 'Frosted Blur',
        VeilStyle.pixelVeil => 'Neon Pixel',
        VeilStyle.noirSilhouette => 'Noir Shadow',
        VeilStyle.confessionMask => 'Confession Mask',
      };
}

/// Condition required for a circle member to unveil a mystery drop.
enum UnlockRule {
  guessClue,
  mutualReactions,
  instantCircle;

  String get label => switch (this) {
        UnlockRule.guessClue => 'Guess the Clue',
        UnlockRule.mutualReactions => 'Mutual Reactions',
        UnlockRule.instantCircle => 'Tap to Unveil',
      };
}

/// Snapchat-style real-time camera & snap color grading presets.
enum SnapFilterPreset {
  normal,
  cyberNeon,
  sunsetFilm,
  noirBw,
  retroGlow;

  String get label => switch (this) {
        SnapFilterPreset.normal => 'Normal',
        SnapFilterPreset.cyberNeon => 'Cyber Neon',
        SnapFilterPreset.sunsetFilm => 'Sunset Film',
        SnapFilterPreset.noirBw => 'Noir B&W',
        SnapFilterPreset.retroGlow => 'Retro Glow',
      };

  ColorFilter? get colorFilter => switch (this) {
        SnapFilterPreset.normal => null,
        SnapFilterPreset.cyberNeon => const ColorFilter.matrix(<double>[
            1.15, 0, 0.25, 0, 0,
            0, 1.05, 0.2, 0, 0,
            0.25, 0.1, 1.35, 0, 10,
            0, 0, 0, 1, 0,
          ]),
        SnapFilterPreset.sunsetFilm => const ColorFilter.matrix(<double>[
            1.28, 0.12, 0, 0, 12,
            0.05, 1.05, 0, 0, 4,
            0, 0, 0.85, 0, 0,
            0, 0, 0, 1, 0,
          ]),
        SnapFilterPreset.noirBw => const ColorFilter.matrix(<double>[
            0.33, 0.59, 0.08, 0, 0,
            0.33, 0.59, 0.08, 0, 0,
            0.33, 0.59, 0.08, 0, 0,
            0, 0, 0, 1, 0,
          ]),
        SnapFilterPreset.retroGlow => const ColorFilter.matrix(<double>[
            1.12, 0.18, 0.05, 0, 8,
            0.08, 1.1, 0.08, 0, 6,
            0.02, 0.12, 0.92, 0, 12,
            0, 0, 0, 1, 0,
          ]),
      };
}

/// Built-in artistic gradients used for snap cards and reel backdrops.
enum DropThemePreset {
  midnightNeon,
  sunsetChai,
  cyberViolet,
  emeraldMist,
  goldHour;

  String get label => switch (this) {
        DropThemePreset.midnightNeon => 'Midnight Neon',
        DropThemePreset.sunsetChai => 'Sunset Chai',
        DropThemePreset.cyberViolet => 'Cyber Violet',
        DropThemePreset.emeraldMist => 'Emerald Mist',
        DropThemePreset.goldHour => 'Golden Hour',
      };

  List<Color> get gradientColors => switch (this) {
        DropThemePreset.midnightNeon => const <Color>[
            Color(0xFF1A103C),
            Color(0xFF4C1D95),
            Color(0xFFFF4D8D),
          ],
        DropThemePreset.sunsetChai => const <Color>[
            Color(0xFF2B1222),
            Color(0xFFBE185D),
            Color(0xFFF59E0B),
          ],
        DropThemePreset.cyberViolet => const <Color>[
            Color(0xFF0F172A),
            Color(0xFF312E81),
            Color(0xFF22D3EE),
          ],
        DropThemePreset.emeraldMist => const <Color>[
            Color(0xFF062C2B),
            Color(0xFF047857),
            Color(0xFF34D399),
          ],
        DropThemePreset.goldHour => const <Color>[
            Color(0xFF23160A),
            Color(0xFFB45309),
            Color(0xFFFBBF24),
          ],
      };

  IconData get moodIcon => switch (this) {
        DropThemePreset.midnightNeon => Icons.nightlife_rounded,
        DropThemePreset.sunsetChai => Icons.local_cafe_rounded,
        DropThemePreset.cyberViolet => Icons.auto_awesome_rounded,
        DropThemePreset.emeraldMist => Icons.explore_rounded,
        DropThemePreset.goldHour => Icons.wb_sunny_rounded,
      };
}

/// Core VeilCircle entity: a blurred/masked snap or anonymous confession
/// that unlocks when friends guess the clue or hit mutual reactions.
class MysteryDrop {
  const MysteryDrop({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHandle,
    required this.authorEmoji,
    required this.circleId,
    required this.circleName,
    required this.isAnonymous,
    required this.teaserPrompt,
    required this.revealedCaption,
    required this.clueHint,
    required this.clueOptions,
    required this.correctOptionIndex,
    required this.veilStyle,
    required this.unlockRule,
    required this.themePreset,
    required this.requiredReactions,
    required this.currentReactions,
    required this.isUnlocked,
    required this.authorStreak,
    required this.reactionCounts,
    required this.createdAt,
    required this.expiresAt,
    this.sceneTag = '2:14 AM • Terrace',
    this.localImagePath,
    this.mediaUrl,
    this.userReaction,
    this.wrongGuesses = 0,
    this.filterPreset = SnapFilterPreset.normal,
    this.stickerBadge,
    this.overlayCaption,
    this.selfDestructSeconds,
    this.isBurned = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorHandle;
  final String authorEmoji;
  final String circleId;
  final String circleName;
  final bool isAnonymous;
  final String teaserPrompt;
  final String revealedCaption;
  final String clueHint;
  final List<String> clueOptions;
  final int correctOptionIndex;
  final VeilStyle veilStyle;
  final UnlockRule unlockRule;
  final DropThemePreset themePreset;
  final int requiredReactions;
  final int currentReactions;
  final bool isUnlocked;
  final int authorStreak;
  final Map<String, int> reactionCounts;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String sceneTag;
  final String? localImagePath;
  final String? mediaUrl;
  final String? userReaction;
  final int wrongGuesses;
  final SnapFilterPreset filterPreset;
  final String? stickerBadge;
  final String? overlayCaption;
  final int? selfDestructSeconds;
  final bool isBurned;

  bool get isTimedSnap => selfDestructSeconds != null && selfDestructSeconds! > 0;

  String get visibleAuthorName =>
      (isAnonymous && !isUnlocked) ? 'Secret Circle Member' : authorName;

  String get visibleAuthorHandle =>
      (isAnonymous && !isUnlocked) ? '@masked_friend' : authorHandle;

  String get visibleAuthorEmoji =>
      (isAnonymous && !isUnlocked) ? '🎭' : authorEmoji;

  double get unlockProgress {
    if (isUnlocked) return 1.0;
    if (requiredReactions <= 0) return 0.0;
    return (currentReactions / requiredReactions).clamp(0.0, 1.0);
  }

  bool get canUnlockByReaction =>
      unlockRule == UnlockRule.mutualReactions &&
      currentReactions >= requiredReactions;

  bool isGuessCorrect(int optionIndex) => optionIndex == correctOptionIndex;

  int get totalReactionsCount =>
      reactionCounts.values.fold<int>(0, (sum, value) => sum + value);

  MysteryDrop copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorHandle,
    String? authorEmoji,
    String? circleId,
    String? circleName,
    bool? isAnonymous,
    String? teaserPrompt,
    String? revealedCaption,
    String? clueHint,
    List<String>? clueOptions,
    int? correctOptionIndex,
    VeilStyle? veilStyle,
    UnlockRule? unlockRule,
    DropThemePreset? themePreset,
    int? requiredReactions,
    int? currentReactions,
    bool? isUnlocked,
    int? authorStreak,
    Map<String, int>? reactionCounts,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? sceneTag,
    String? localImagePath,
    String? mediaUrl,
    String? userReaction,
    int? wrongGuesses,
    SnapFilterPreset? filterPreset,
    String? stickerBadge,
    String? overlayCaption,
    int? selfDestructSeconds,
    bool? isBurned,
  }) {
    return MysteryDrop(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorHandle: authorHandle ?? this.authorHandle,
      authorEmoji: authorEmoji ?? this.authorEmoji,
      circleId: circleId ?? this.circleId,
      circleName: circleName ?? this.circleName,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      teaserPrompt: teaserPrompt ?? this.teaserPrompt,
      revealedCaption: revealedCaption ?? this.revealedCaption,
      clueHint: clueHint ?? this.clueHint,
      clueOptions: clueOptions ?? this.clueOptions,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      veilStyle: veilStyle ?? this.veilStyle,
      unlockRule: unlockRule ?? this.unlockRule,
      themePreset: themePreset ?? this.themePreset,
      requiredReactions: requiredReactions ?? this.requiredReactions,
      currentReactions: currentReactions ?? this.currentReactions,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      authorStreak: authorStreak ?? this.authorStreak,
      reactionCounts: reactionCounts ?? this.reactionCounts,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      sceneTag: sceneTag ?? this.sceneTag,
      localImagePath: localImagePath ?? this.localImagePath,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      userReaction: userReaction ?? this.userReaction,
      wrongGuesses: wrongGuesses ?? this.wrongGuesses,
      filterPreset: filterPreset ?? this.filterPreset,
      stickerBadge: stickerBadge ?? this.stickerBadge,
      overlayCaption: overlayCaption ?? this.overlayCaption,
      selfDestructSeconds: selfDestructSeconds ?? this.selfDestructSeconds,
      isBurned: isBurned ?? this.isBurned,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'authorHandle': authorHandle,
      'authorEmoji': authorEmoji,
      'circleId': circleId,
      'circleName': circleName,
      'isAnonymous': isAnonymous,
      'teaserPrompt': teaserPrompt,
      'revealedCaption': revealedCaption,
      'clueHint': clueHint,
      'clueOptions': clueOptions,
      'correctOptionIndex': correctOptionIndex,
      'veilStyle': veilStyle.name,
      'unlockRule': unlockRule.name,
      'themePreset': themePreset.name,
      'requiredReactions': requiredReactions,
      'currentReactions': currentReactions,
      'isUnlocked': isUnlocked,
      'authorStreak': authorStreak,
      'reactionCounts': reactionCounts,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'sceneTag': sceneTag,
      'localImagePath': localImagePath,
      'mediaUrl': mediaUrl,
      'userReaction': userReaction,
      'wrongGuesses': wrongGuesses,
      'filterPreset': filterPreset.name,
      'stickerBadge': stickerBadge,
      'overlayCaption': overlayCaption,
      'selfDestructSeconds': selfDestructSeconds,
      'isBurned': isBurned,
    };
  }

  factory MysteryDrop.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['clueOptions'] as List<dynamic>? ?? <dynamic>[];
    final rawReactions =
        json['reactionCounts'] as Map<String, dynamic>? ?? <String, dynamic>{};

    return MysteryDrop(
      id: (json['id'] as String?) ?? '',
      authorId: (json['authorId'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Circle Friend',
      authorHandle: (json['authorHandle'] as String?) ?? '@friend',
      authorEmoji: (json['authorEmoji'] as String?) ?? '✨',
      circleId: (json['circleId'] as String?) ?? 'c1',
      circleName: (json['circleName'] as String?) ?? 'Close Circle',
      isAnonymous: (json['isAnonymous'] as bool?) ?? false,
      teaserPrompt: (json['teaserPrompt'] as String?) ?? '',
      revealedCaption: (json['revealedCaption'] as String?) ?? '',
      clueHint: (json['clueHint'] as String?) ?? '',
      clueOptions: rawOptions.map((dynamic e) => e.toString()).toList(),
      correctOptionIndex: (json['correctOptionIndex'] as int?) ?? 0,
      veilStyle: VeilStyle.values.firstWhere(
        (e) => e.name == json['veilStyle'],
        orElse: () => VeilStyle.frostedBlur,
      ),
      unlockRule: UnlockRule.values.firstWhere(
        (e) => e.name == json['unlockRule'],
        orElse: () => UnlockRule.guessClue,
      ),
      themePreset: DropThemePreset.values.firstWhere(
        (e) => e.name == json['themePreset'],
        orElse: () => DropThemePreset.midnightNeon,
      ),
      requiredReactions: (json['requiredReactions'] as int?) ?? 3,
      currentReactions: (json['currentReactions'] as int?) ?? 0,
      isUnlocked: (json['isUnlocked'] as bool?) ?? false,
      authorStreak: (json['authorStreak'] as int?) ?? 1,
      reactionCounts: rawReactions.map(
        (key, value) => MapEntry<String, int>(key, (value as num).toInt()),
      ),
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      expiresAt: DateTime.tryParse((json['expiresAt'] as String?) ?? '') ??
          DateTime.now().add(const Duration(hours: 24)),
      sceneTag: (json['sceneTag'] as String?) ?? 'Live Moment',
      localImagePath: json['localImagePath'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      userReaction: json['userReaction'] as String?,
      wrongGuesses: (json['wrongGuesses'] as int?) ?? 0,
      filterPreset: SnapFilterPreset.values.firstWhere(
        (e) => e.name == json['filterPreset'],
        orElse: () => SnapFilterPreset.normal,
      ),
      stickerBadge: json['stickerBadge'] as String?,
      overlayCaption: json['overlayCaption'] as String?,
      selfDestructSeconds: json['selfDestructSeconds'] as int?,
      isBurned: (json['isBurned'] as bool?) ?? false,
    );
  }
}
