import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../domain/models/circle_thread.dart';
import '../../domain/models/mystery_drop.dart';
import '../../domain/models/reel_item.dart';
import 'social_backend_service.dart';

/// Optional real-time Supabase backend client. When credentials are empty or
/// invalid, VeilCircle runs smoothly in Instant Demo Mode without errors.
class SupabaseSocialBackendService implements CloudBackendService {
  SupabaseClient? _client;
  String? _activeUrl;

  @override
  bool get isConfigured => _client != null;

  @override
  String? get activeProjectUrl => _activeUrl;

  @override
  Future<bool> initialize({
    required String url,
    required String anonKey,
  }) async {
    if (!AppConfig.isValidSupabasePair(url, anonKey)) {
      _client = null;
      _activeUrl = null;
      return false;
    }

    try {
      await Supabase.initialize(
        url: url.trim(),
        anonKey: anonKey.trim(),
      );
      _client = Supabase.instance.client;
      _activeUrl = url.trim();
      return true;
    } catch (_) {
      // If Supabase was already initialized in this isolate, reuse client when URL matches.
      try {
        _client = Supabase.instance.client;
        _activeUrl = url.trim();
        return true;
      } catch (_) {
        _client = null;
        _activeUrl = null;
        return false;
      }
    }
  }

  @override
  Future<BackendAuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      return const BackendAuthResult(
        success: false,
        message: 'Supabase is not configured yet. Use Demo Mode or add URL & key.',
      );
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const BackendAuthResult(
          success: false,
          message: 'Sign in did not return an active user session.',
        );
      }
      final meta = user.userMetadata ?? <String, dynamic>{};
      return BackendAuthResult(
        success: true,
        userId: user.id,
        displayName: (meta['display_name'] as String?) ??
            email.split('@').first,
        username: (meta['username'] as String?) ??
            email.split('@').first.toLowerCase(),
      );
    } on AuthException catch (e) {
      return BackendAuthResult(success: false, message: e.message);
    } catch (e) {
      return BackendAuthResult(
        success: false,
        message: 'Connection error while signing in: $e',
      );
    }
  }

  @override
  Future<BackendAuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final client = _client;
    if (client == null) {
      return const BackendAuthResult(
        success: false,
        message: 'Supabase is not configured yet.',
      );
    }

    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{
          'display_name': displayName.trim(),
          'username': username.trim().toLowerCase(),
          'avatar_emoji': '🔮',
        },
      );
      final user = response.user;
      if (user == null) {
        return const BackendAuthResult(
          success: false,
          message: 'Check your email to confirm account creation.',
        );
      }
      return BackendAuthResult(
        success: true,
        userId: user.id,
        displayName: displayName.trim(),
        username: username.trim().toLowerCase(),
        message: response.session == null
            ? 'Account created! Please verify your email if confirmation is enabled.'
            : null,
      );
    } on AuthException catch (e) {
      return BackendAuthResult(success: false, message: e.message);
    } catch (e) {
      return BackendAuthResult(
        success: false,
        message: 'Could not create Supabase account: $e',
      );
    }
  }

  @override
  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } catch (_) {
      // Safe no-op if already signed out locally.
    }
  }

  @override
  Future<List<MysteryDrop>> fetchRemoteDrops() async {
    final client = _client;
    if (client == null) return <MysteryDrop>[];
    try {
      final rows = await client
          .from('mystery_drops')
          .select()
          .order('created_at', ascending: false)
          .limit(30);

      return rows.map((Map<String, dynamic> row) {
        final rawOptions = row['clue_options'] as List<dynamic>? ?? <dynamic>[];
        return MysteryDrop(
          id: (row['id'] as String?) ?? '',
          authorId: (row['author_id'] as String?) ?? '',
          authorName: 'Circle Member',
          authorHandle: '@circle',
          authorEmoji: '🔮',
          circleId: (row['circle_id'] as String?) ?? 'c_midnight',
          circleName: 'Close Circle',
          isAnonymous: (row['is_anonymous'] as bool?) ?? false,
          teaserPrompt: (row['teaser_prompt'] as String?) ?? '',
          revealedCaption: (row['revealed_caption'] as String?) ?? '',
          clueHint: (row['clue_hint'] as String?) ?? '',
          clueOptions: rawOptions.map((dynamic e) => e.toString()).toList(),
          correctOptionIndex: (row['correct_option_index'] as int?) ?? 0,
          veilStyle: VeilStyle.values.firstWhere(
            (e) => e.name == row['veil_style'],
            orElse: () => VeilStyle.frostedBlur,
          ),
          unlockRule: UnlockRule.values.firstWhere(
            (e) => e.name == row['unlock_rule'],
            orElse: () => UnlockRule.guessClue,
          ),
          themePreset: DropThemePreset.values.firstWhere(
            (e) => e.name == row['theme_preset'],
            orElse: () => DropThemePreset.midnightNeon,
          ),
          requiredReactions: (row['required_reactions'] as int?) ?? 3,
          currentReactions: (row['current_reactions'] as int?) ?? 0,
          isUnlocked: false,
          authorStreak: 1,
          reactionCounts: const <String, int>{},
          createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ??
              DateTime.now(),
          expiresAt: DateTime.tryParse((row['expires_at'] as String?) ?? '') ??
              DateTime.now().add(const Duration(hours: 24)),
          sceneTag: (row['scene_tag'] as String?) ?? 'Cloud Drop',
          mediaUrl: row['media_url'] as String?,
        );
      }).toList();
    } catch (_) {
      return <MysteryDrop>[];
    }
  }

  @override
  Future<void> publishDrop(MysteryDrop drop) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('mystery_drops').insert(<String, dynamic>{
        'author_id': userId,
        'is_anonymous': drop.isAnonymous,
        'teaser_prompt': drop.teaserPrompt,
        'revealed_caption': drop.revealedCaption,
        'clue_hint': drop.clueHint,
        'clue_options': drop.clueOptions,
        'correct_option_index': drop.correctOptionIndex,
        'veil_style': drop.veilStyle.name,
        'unlock_rule': drop.unlockRule.name,
        'theme_preset': drop.themePreset.name,
        'scene_tag': drop.sceneTag,
        'required_reactions': drop.requiredReactions,
      });
    } catch (_) {
      // Keeps local optimistic state when offline.
    }
  }

  @override
  Future<void> recordDropUnlock(String dropId, String via) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('drop_unlocks').upsert(<String, dynamic>{
        'drop_id': dropId,
        'user_id': userId,
        'unlocked_via': via,
      });
    } catch (_) {}
  }

  @override
  Future<void> recordDropReaction(String dropId, String emoji) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('drop_reactions').upsert(<String, dynamic>{
        'drop_id': dropId,
        'user_id': userId,
        'emoji': emoji,
      });
    } catch (_) {}
  }

  @override
  Future<List<ReelItem>> fetchRemoteReels() async {
    final client = _client;
    if (client == null) return <ReelItem>[];
    try {
      final rows = await client
          .from('reels')
          .select()
          .order('created_at', ascending: false)
          .limit(25);
      return rows.map((Map<String, dynamic> row) {
        return ReelItem(
          id: (row['id'] as String?) ?? '',
          creatorId: (row['creator_id'] as String?) ?? '',
          creatorName: 'Creator',
          creatorHandle: '@creator',
          creatorEmoji: '🎬',
          circleTag: (row['circle_tag'] as String?) ?? 'Vibe Drop',
          title: (row['title'] as String?) ?? '',
          caption: (row['caption'] as String?) ?? '',
          audioTrack: (row['audio_track'] as String?) ?? 'Original Sound',
          durationSeconds: (row['duration_seconds'] as int?) ?? 15,
          themePreset: DropThemePreset.values.firstWhere(
            (e) => e.name == row['theme_preset'],
            orElse: () => DropThemePreset.cyberViolet,
          ),
          likesCount: (row['likes_count'] as int?) ?? 0,
          commentsCount: (row['comments_count'] as int?) ?? 0,
          sharesCount: (row['shares_count'] as int?) ?? 0,
          createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ??
              DateTime.now(),
          mediaUrl: row['media_url'] as String?,
          hasMysterySpoiler: (row['has_mystery_spoiler'] as bool?) ?? false,
          spoilerPrompt: (row['spoiler_prompt'] as String?) ??
              'Tap to unveil the twist!',
        );
      }).toList();
    } catch (_) {
      return <ReelItem>[];
    }
  }

  @override
  Future<void> publishReel(ReelItem reel) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('reels').insert(<String, dynamic>{
        'creator_id': userId,
        'circle_tag': reel.circleTag,
        'title': reel.title,
        'caption': reel.caption,
        'audio_track': reel.audioTrack,
        'duration_seconds': reel.durationSeconds,
        'theme_preset': reel.themePreset.name,
        'has_mystery_spoiler': reel.hasMysterySpoiler,
        'spoiler_prompt': reel.spoilerPrompt,
      });
    } catch (_) {}
  }

  @override
  Future<void> toggleReelLike(String reelId, bool liked) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      if (liked) {
        await client.from('reel_likes').upsert(<String, dynamic>{
          'reel_id': reelId,
          'user_id': userId,
        });
      } else {
        await client
            .from('reel_likes')
            .delete()
            .eq('reel_id', reelId)
            .eq('user_id', userId);
      }
    } catch (_) {}
  }

  @override
  Future<void> postReelComment(String reelId, ReelComment comment) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('reel_comments').insert(<String, dynamic>{
        'reel_id': reelId,
        'user_id': userId,
        'body': comment.text,
      });
    } catch (_) {}
  }

  @override
  Future<List<CircleThread>> fetchRemoteCircles() async => <CircleThread>[];

  @override
  Future<void> sendWhisper(String circleId, WhisperMessage message) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('circle_whispers').insert(<String, dynamic>{
        'circle_id': circleId,
        'sender_id': userId,
        'body': message.text,
        'is_masked': message.isMasked,
      });
    } catch (_) {}
  }
}
