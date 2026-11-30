import 'package:flutter/foundation.dart';

import '../../../data/repositories/social_repository.dart';
import '../../../domain/models/circle_thread.dart';
import '../../../domain/models/user_profile.dart';

/// ViewModel managing Close Circles, Streak Leaderboard, and Whisper Rooms.
class CirclesViewModel extends ChangeNotifier {
  CirclesViewModel({required SocialRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepositoryChanged);
  }

  final SocialRepository _repository;

  List<CircleThread> get circles => _repository.circles;
  UserProfile get currentUser => _repository.currentUser;
  List<UserProfile> get friends => _repository.friends;

  Future<void> toggleGhostMode() => _repository.toggleGhostMode();

  /// Combined streak leaderboard sorted from highest daily streak to lowest.
  List<UserProfile> get streakLeaderboard {
    final all = <UserProfile>[_repository.currentUser, ..._repository.friends];
    all.sort((UserProfile a, UserProfile b) =>
        b.streakCount.compareTo(a.streakCount));
    return all;
  }

  CircleThread? circleById(String id) {
    for (final c in _repository.circles) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> revealWhisper(String circleId, String messageId) {
    return _repository.revealWhisper(
      circleId: circleId,
      messageId: messageId,
    );
  }

  Future<void> sendWhisper({
    required String circleId,
    required String text,
    bool isMasked = false,
  }) {
    return _repository.sendWhisper(
      circleId: circleId,
      text: text,
      isMasked: isMasked,
    );
  }

  void _onRepositoryChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
