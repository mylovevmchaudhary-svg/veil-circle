import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../domain/models/app_snapshot.dart';
import '../../domain/models/circle_thread.dart';
import '../../domain/models/mystery_drop.dart';
import '../../domain/models/reel_item.dart';
import '../../domain/models/user_profile.dart';
import 'social_backend_service.dart';

/// Persists snapshots locally via SharedPreferences and builds rich Demo Mode
/// seed data so VeilCircle works immediately without backend setup.
class SharedPreferencesStorageService implements SocialStorageService {
  SharedPreferencesStorageService({SharedPreferences? preferences})
      : _injectedPrefs = preferences;

  final SharedPreferences? _injectedPrefs;

  Future<SharedPreferences> get _prefs async =>
      _injectedPrefs ?? SharedPreferences.getInstance();

  @override
  Future<AppSnapshot?> loadSnapshot() async {
    final prefs = await _prefs;
    final raw = prefs.getString(AppConfig.storageKeySnapshot);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSnapshot.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSnapshot(AppSnapshot snapshot) async {
    final prefs = await _prefs;
    await prefs.setString(
      AppConfig.storageKeySnapshot,
      jsonEncode(snapshot.toJson()),
    );
  }

  @override
  Future<void> clearSnapshot() async {
    final prefs = await _prefs;
    await prefs.remove(AppConfig.storageKeySnapshot);
  }

  @override
  Future<({String url, String anonKey})> loadSupabaseCredentials() async {
    final prefs = await _prefs;
    final savedUrl = prefs.getString(AppConfig.storageKeySupabaseUrl) ?? '';
    final savedKey = prefs.getString(AppConfig.storageKeySupabaseAnon) ?? '';
    final url =
        savedUrl.isNotEmpty ? savedUrl : AppConfig.defaultSupabaseUrl;
    final key =
        savedKey.isNotEmpty ? savedKey : AppConfig.defaultSupabaseAnonKey;
    return (url: url, anonKey: key);
  }

  @override
  Future<void> saveSupabaseCredentials(String url, String anonKey) async {
    final prefs = await _prefs;
    await prefs.setString(AppConfig.storageKeySupabaseUrl, url.trim());
    await prefs.setString(AppConfig.storageKeySupabaseAnon, anonKey.trim());
  }
}

/// Generates realistic, engaging starter data for VeilCircle Demo Mode.
class DemoSeedFactory {
  const DemoSeedFactory._();

  static AppSnapshot createInitialSnapshot({
    bool isAuthenticated = false,
    String displayName = 'Aryan Mehta',
    String username = 'aryan_vibes',
    String avatarEmoji = '🕶️',
  }) {
    final now = DateTime.now();

    final currentUser = UserProfile(
      id: 'user_me',
      username: username,
      displayName: displayName,
      avatarEmoji: avatarEmoji,
      accentHex: 0xFF8B5CF6,
      bio: 'Chasing midnight chai, neon streets & unfiltered circle secrets.',
      streakCount: 14,
      auraPoints: 1280,
      dropsUnveiled: 29,
      secretsShared: 11,
      moodBadge: 'Midnight Detective',
    );

    const friends = <UserProfile>[
      UserProfile(
        id: 'u_zoya',
        username: 'zoya.raw',
        displayName: 'Zoya',
        avatarEmoji: '🦋',
        accentHex: 0xFFFF4D8D,
        bio: 'Film camera + late night playlists',
        streakCount: 19,
        auraPoints: 2140,
        dropsUnveiled: 42,
        secretsShared: 16,
        hasUnrevealedDrop: true,
        moodBadge: 'Vinyl & Rain',
        radarSpot: 'Marine Drive',
      ),
      UserProfile(
        id: 'u_kabir',
        username: 'kabir_99',
        displayName: 'Kabir',
        avatarEmoji: '⚡',
        accentHex: 0xFF22D3EE,
        bio: 'Always up for 2 AM rides',
        streakCount: 14,
        auraPoints: 1690,
        dropsUnveiled: 31,
        secretsShared: 12,
        hasUnrevealedDrop: true,
        moodBadge: 'Rooftop Jam',
        radarSpot: 'Ghat Highway',
      ),
      UserProfile(
        id: 'u_meera',
        username: 'meera.snap',
        displayName: 'Meera',
        avatarEmoji: '🌸',
        accentHex: 0xFFFFB020,
        bio: 'Secret artist in the squad',
        streakCount: 27,
        auraPoints: 2890,
        dropsUnveiled: 55,
        secretsShared: 21,
        hasUnrevealedDrop: true,
        moodBadge: 'Secret Sketch',
        radarSpot: 'Art Studio',
      ),
      UserProfile(
        id: 'u_rohan',
        username: 'rohan_x',
        displayName: 'Rohan',
        avatarEmoji: '🎧',
        accentHex: 0xFF34D399,
        bio: 'Beatmaker | Chai connoisseur',
        streakCount: 9,
        auraPoints: 980,
        dropsUnveiled: 18,
        secretsShared: 8,
        hasUnrevealedDrop: false,
        moodBadge: 'Studio Mode',
        radarSpot: 'Balcony Lab',
      ),
    ];

    final drops = <MysteryDrop>[
      MysteryDrop(
        id: 'drop_1',
        authorId: 'u_zoya',
        authorName: 'Zoya',
        authorHandle: '@zoya.raw',
        authorEmoji: '🦋',
        circleId: 'c_midnight',
        circleName: 'Chai & Midnight',
        isAnonymous: false,
        teaserPrompt:
            'Guess where half the squad sneaked out after college fest without telling anyone 👀',
        revealedCaption:
            '3:00 AM Marine Drive kulhad chai + acoustic guitar session before the first metro!',
        clueHint: 'Hint: Ocean breeze + Rs. 20 clay cups.',
        clueOptions: const <String>[
          'Marine Drive Chai Tapri',
          'Library Roof',
          'Airport Parking',
          'Hostel Canteen',
        ],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.frostedBlur,
        unlockRule: UnlockRule.guessClue,
        themePreset: DropThemePreset.sunsetChai,
        requiredReactions: 2,
        currentReactions: 1,
        isUnlocked: false,
        authorStreak: 19,
        reactionCounts: const <String, int>{'🔥': 6, '🤯': 4, '🫶': 5},
        createdAt: now.subtract(const Duration(minutes: 28)),
        expiresAt: now.add(const Duration(hours: 23, minutes: 32)),
        sceneTag: '03:00 AM • Seaface',
      ),
      MysteryDrop(
        id: 'drop_2',
        authorId: 'u_meera',
        authorName: 'Meera',
        authorHandle: '@meera.snap',
        authorEmoji: '🌸',
        circleId: 'c_college',
        circleName: 'College Squad',
        isAnonymous: true,
        teaserPrompt:
            'CONFESSION: Someone in this circle actually got a callback for the indie film role — guess who!',
        revealedCaption:
            'It was ME! Shooting starts next Friday — kept it veiled until the contract got signed 🎬✨',
        clueHint: 'Hint: Always carries a sketchbook & shoots 35mm film.',
        clueOptions: const <String>[
          'Kabir',
          'Meera',
          'Rohan',
        ],
        correctOptionIndex: 1,
        veilStyle: VeilStyle.confessionMask,
        unlockRule: UnlockRule.guessClue,
        themePreset: DropThemePreset.midnightNeon,
        requiredReactions: 3,
        currentReactions: 2,
        isUnlocked: false,
        authorStreak: 27,
        reactionCounts: const <String, int>{'🤯': 9, '🎉': 7, '🔥': 5},
        createdAt: now.subtract(const Duration(hours: 2)),
        expiresAt: now.add(const Duration(hours: 22)),
        sceneTag: 'Secret Confession • Masked Sender',
      ),
      MysteryDrop(
        id: 'drop_3',
        authorId: 'u_kabir',
        authorName: 'Kabir',
        authorHandle: '@kabir_99',
        authorEmoji: '⚡',
        circleId: 'c_midnight',
        circleName: 'Chai & Midnight',
        isAnonymous: false,
        teaserPrompt:
            '2/3 circle reactions needed to unveil what happened to my bike keys on the hill ride 😅',
        revealedCaption:
            'Dropped them inside a helmet bag 15 km up the ghat — had to hitchhike on a milk van back!',
        clueHint: 'Send any quick reaction below to hit 3/3 and unlock!',
        clueOptions: const <String>[],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.pixelVeil,
        unlockRule: UnlockRule.mutualReactions,
        themePreset: DropThemePreset.cyberViolet,
        requiredReactions: 3,
        currentReactions: 2,
        isUnlocked: false,
        authorStreak: 14,
        reactionCounts: const <String, int>{'😂': 8, '🔥': 4},
        createdAt: now.subtract(const Duration(hours: 4)),
        expiresAt: now.add(const Duration(hours: 20)),
        sceneTag: '11:40 PM • Highway Ride',
      ),
      MysteryDrop(
        id: 'drop_4',
        authorId: 'u_rohan',
        authorName: 'Rohan',
        authorHandle: '@rohan_x',
        authorEmoji: '🎧',
        circleId: 'c_creators',
        circleName: 'Creator Lab',
        isAnonymous: false,
        teaserPrompt:
            'First rough beat for our circle anthem — tap to unveil the studio session card.',
        revealedCaption:
            'Recorded tabla + synth bass on a rainy balcony! Full snippet dropping in Reels tonight.',
        clueHint: 'Direct circle preview ready.',
        clueOptions: const <String>[],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.noirSilhouette,
        unlockRule: UnlockRule.instantCircle,
        themePreset: DropThemePreset.emeraldMist,
        requiredReactions: 1,
        currentReactions: 4,
        isUnlocked: true,
        authorStreak: 9,
        reactionCounts: const <String, int>{'🎧': 11, '🔥': 7, '🫶': 6},
        createdAt: now.subtract(const Duration(hours: 6)),
        expiresAt: now.add(const Duration(hours: 18)),
        sceneTag: 'Balcony Studio • 128 BPM',
      ),
      MysteryDrop(
        id: 'drop_5',
        authorId: 'u_kabir',
        authorName: 'Kabir',
        authorHandle: '@kabir_99',
        authorEmoji: '⚡',
        circleId: 'c_midnight',
        circleName: 'Chai & Midnight',
        isAnonymous: false,
        teaserPrompt:
            '5-second View-Once Bomb Snap! Tap to unveil before it self-destructs 💣',
        revealedCaption:
            'Secret backstage pass for tomorrow night’s rooftop gig — see you at 9 PM!',
        clueHint: 'Tap to unveil — vanishes 5s after viewing!',
        clueOptions: const <String>[],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.pixelVeil,
        unlockRule: UnlockRule.instantCircle,
        themePreset: DropThemePreset.midnightNeon,
        requiredReactions: 1,
        currentReactions: 3,
        isUnlocked: false,
        authorStreak: 14,
        reactionCounts: const <String, int>{'💣': 5, '🔥': 4},
        createdAt: now.subtract(const Duration(minutes: 12)),
        expiresAt: now.add(const Duration(hours: 23, minutes: 48)),
        sceneTag: 'VIP Pass • 5s Snap',
        filterPreset: SnapFilterPreset.cyberNeon,
        stickerBadge: '💣',
        overlayCaption: '5s View-Once!',
        selfDestructSeconds: 5,
      ),
    ];

    final reels = <ReelItem>[
      ReelItem(
        id: 'reel_1',
        creatorId: 'u_zoya',
        creatorName: 'Zoya',
        creatorHandle: '@zoya.raw',
        creatorEmoji: '🦋',
        circleTag: 'Chai & Midnight',
        title: 'Neon Monsoon Walk in 15 Seconds',
        caption:
            'POV: Streetlights hitting wet asphalt after everyone thought the plan got cancelled 🌧️✨',
        audioTrack: 'Khwab (Lo-Fi Midnight Flip) • Zoya',
        durationSeconds: 15,
        themePreset: DropThemePreset.midnightNeon,
        likesCount: 428,
        commentsCount: 2,
        sharesCount: 39,
        createdAt: now.subtract(const Duration(hours: 1)),
        hasMysterySpoiler: true,
        spoilerPrompt: 'Tap the Veil badge to see who photobombed the ending!',
        isSpoilerRevealed: false,
        comments: <ReelComment>[
          ReelComment(
            id: 'rc_1',
            authorName: 'Kabir',
            authorHandle: '@kabir_99',
            authorEmoji: '⚡',
            text: 'That rain reflection transition is unreal 🔥',
            createdAt: now.subtract(const Duration(minutes: 40)),
          ),
          ReelComment(
            id: 'rc_2',
            authorName: 'Meera',
            authorHandle: '@meera.snap',
            authorEmoji: '🌸',
            text: 'Wait for the ending photobomb 😂',
            createdAt: now.subtract(const Duration(minutes: 18)),
          ),
        ],
      ),
      ReelItem(
        id: 'reel_2',
        creatorId: 'u_rohan',
        creatorName: 'Rohan',
        creatorHandle: '@rohan_x',
        creatorEmoji: '🎧',
        circleTag: 'Creator Lab',
        title: 'Turning Street Chai Clinks into a Drop',
        caption:
            'Sampled spoon-on-glass beats at the corner stall + 808 sub bass. Headphones recommended 🎧',
        audioTrack: 'Tapri 808 (Unreleased) • Rohan',
        durationSeconds: 22,
        themePreset: DropThemePreset.sunsetChai,
        likesCount: 892,
        commentsCount: 1,
        sharesCount: 104,
        createdAt: now.subtract(const Duration(hours: 3)),
        isLiked: true,
        comments: <ReelComment>[
          ReelComment(
            id: 'rc_3',
            authorName: 'Zoya',
            authorHandle: '@zoya.raw',
            authorEmoji: '🦋',
            text: 'Drop this on Spotify asap!!',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
      ),
      ReelItem(
        id: 'reel_3',
        creatorId: 'u_kabir',
        creatorName: 'Kabir',
        creatorHandle: '@kabir_99',
        creatorEmoji: '⚡',
        circleTag: 'Hill Ride',
        title: 'Golden Hour Switchbacks — Spoiler Cut',
        caption:
            'Zero traffic, mist over the valley, and a surprise pitstop nobody guessed.',
        audioTrack: 'Solar Drift • Indie Waves',
        durationSeconds: 18,
        themePreset: DropThemePreset.goldHour,
        likesCount: 315,
        commentsCount: 0,
        sharesCount: 24,
        createdAt: now.subtract(const Duration(hours: 7)),
        hasMysterySpoiler: true,
        spoilerPrompt: 'Spoiler Veiled: Unveil where we spotted a leopard!',
      ),
      ReelItem(
        id: 'reel_4',
        creatorId: 'u_meera',
        creatorName: 'Meera',
        creatorHandle: '@meera.snap',
        creatorEmoji: '🌸',
        circleTag: 'Secret Sketch',
        title: 'Drawing Friends from 1-Line Memory',
        caption:
            'Tried sketching our entire circle without looking at the paper — tag yourself in the chaos 🎨',
        audioTrack: 'Paper & Ink • Acoustic Loop',
        durationSeconds: 19,
        themePreset: DropThemePreset.emeraldMist,
        likesCount: 610,
        commentsCount: 0,
        sharesCount: 53,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
    ];

    final circles = <CircleThread>[
      CircleThread(
        id: 'c_midnight',
        name: 'Chai & Midnight',
        emoji: '☕',
        vibeTag: 'Night Owls • 19d Streak',
        memberCount: 6,
        streakDays: 19,
        pendingVeilsCount: 2,
        accentHex: 0xFFFF4D8D,
        lastActivity: now.subtract(const Duration(minutes: 6)),
        messages: <WhisperMessage>[
          WhisperMessage(
            id: 'w_1',
            senderId: 'u_zoya',
            senderName: 'Zoya',
            senderEmoji: '🦋',
            text: 'Who is bringing extra hoodies for tonight’s terrace hangout?',
            createdAt: now.subtract(const Duration(minutes: 34)),
          ),
          WhisperMessage(
            id: 'w_2',
            senderId: 'u_kabir',
            senderName: 'Kabir',
            senderEmoji: '⚡',
            text: 'Secret plan: I ordered masala fries + brownies for everyone 🤫',
            createdAt: now.subtract(const Duration(minutes: 14)),
            isMasked: true,
            isRevealed: false,
          ),
          WhisperMessage(
            id: 'w_3',
            senderId: 'user_me',
            senderName: displayName,
            senderEmoji: avatarEmoji,
            text: 'Streak saved for Day 14! Dropping a veiled snap in 5 mins.',
            createdAt: now.subtract(const Duration(minutes: 6)),
            isMine: true,
          ),
        ],
      ),
      CircleThread(
        id: 'c_college',
        name: 'College Squad',
        emoji: '🎭',
        vibeTag: 'Confessions • 27d Streak',
        memberCount: 9,
        streakDays: 27,
        pendingVeilsCount: 1,
        accentHex: 0xFF8B5CF6,
        lastActivity: now.subtract(const Duration(minutes: 52)),
        messages: <WhisperMessage>[
          WhisperMessage(
            id: 'w_4',
            senderId: 'u_meera',
            senderName: 'Meera',
            senderEmoji: '🌸',
            text: 'Okay nobody guessed my confession on the first try 😂',
            createdAt: now.subtract(const Duration(hours: 1)),
          ),
          WhisperMessage(
            id: 'w_5',
            senderId: 'u_rohan',
            senderName: 'Rohan',
            senderEmoji: '🎧',
            text: 'Masked hint: Check the auditorium backstage photo!',
            createdAt: now.subtract(const Duration(minutes: 52)),
            isMasked: true,
            isRevealed: false,
          ),
        ],
      ),
      CircleThread(
        id: 'c_creators',
        name: 'Creator Lab',
        emoji: '🎬',
        vibeTag: 'Reels & Beats • 9d Streak',
        memberCount: 5,
        streakDays: 9,
        pendingVeilsCount: 0,
        accentHex: 0xFF22D3EE,
        lastActivity: now.subtract(const Duration(hours: 3)),
        messages: <WhisperMessage>[
          WhisperMessage(
            id: 'w_6',
            senderId: 'u_rohan',
            senderName: 'Rohan',
            senderEmoji: '🎧',
            text: 'Who wants to shoot a split-screen reel on the new 808 beat?',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
      ),
    ];

    return AppSnapshot(
      isAuthenticated: isAuthenticated,
      isDemoMode: true,
      currentUser: currentUser,
      friends: friends,
      drops: drops,
      reels: reels,
      circles: circles,
    );
  }
}
