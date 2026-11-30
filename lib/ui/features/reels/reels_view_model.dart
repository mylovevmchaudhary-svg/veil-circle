import 'package:flutter/foundation.dart';

import '../../../data/repositories/social_repository.dart';
import '../../../domain/models/reel_item.dart';

/// ViewModel managing the vertical Reels feed, likes, comments, and spoiler unveils.
class ReelsViewModel extends ChangeNotifier {
  ReelsViewModel({required SocialRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepositoryChanged);
  }

  final SocialRepository _repository;
  int _activeIndex = 0;

  List<ReelItem> get reels => _repository.reels;
  int get activeIndex => _activeIndex;

  void setActiveIndex(int index) {
    if (_activeIndex == index) return;
    _activeIndex = index;
    notifyListeners();
  }

  Future<void> toggleLike(String reelId, {bool forceLike = false}) {
    return _repository.toggleReelLike(reelId, forceLike: forceLike);
  }

  Future<void> toggleSave(String reelId) {
    return _repository.toggleReelSave(reelId);
  }

  Future<void> toggleFollow(String reelId) {
    return _repository.toggleFollowReelCreator(reelId);
  }

  Future<void> unveilSpoiler(String reelId) {
    return _repository.unveilReelSpoiler(reelId);
  }

  Future<void> addComment(String reelId, String text) {
    return _repository.addReelComment(reelId: reelId, text: text);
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
