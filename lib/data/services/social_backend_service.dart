import '../../domain/models/app_snapshot.dart';
import '../../domain/models/circle_thread.dart';
import '../../domain/models/mystery_drop.dart';
import '../../domain/models/reel_item.dart';

/// Result of signing in or connecting to a social backend.
class BackendAuthResult {
  const BackendAuthResult({
    required this.success,
    this.message,
    this.userId,
    this.displayName,
    this.username,
  });

  final bool success;
  final String? message;
  final String? userId;
  final String? displayName;
  final String? username;
}

/// Contract for persisting and synchronizing VeilCircle state locally or in cloud.
abstract class SocialStorageService {
  Future<AppSnapshot?> loadSnapshot();
  Future<void> saveSnapshot(AppSnapshot snapshot);
  Future<void> clearSnapshot();

  Future<({String url, String anonKey})> loadSupabaseCredentials();
  Future<void> saveSupabaseCredentials(String url, String anonKey);
}

/// Optional live cloud synchronization contract backed by Supabase.
abstract class CloudBackendService {
  bool get isConfigured;
  String? get activeProjectUrl;

  Future<bool> initialize({
    required String url,
    required String anonKey,
  });

  Future<BackendAuthResult> signIn({
    required String email,
    required String password,
  });

  Future<BackendAuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  });

  Future<void> signOut();

  Future<List<MysteryDrop>> fetchRemoteDrops();
  Future<void> publishDrop(MysteryDrop drop);
  Future<void> recordDropUnlock(String dropId, String via);
  Future<void> recordDropReaction(String dropId, String emoji);

  Future<List<ReelItem>> fetchRemoteReels();
  Future<void> publishReel(ReelItem reel);
  Future<void> toggleReelLike(String reelId, bool liked);
  Future<void> postReelComment(String reelId, ReelComment comment);

  Future<List<CircleThread>> fetchRemoteCircles();
  Future<void> sendWhisper(String circleId, WhisperMessage message);
}
