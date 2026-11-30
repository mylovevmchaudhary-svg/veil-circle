import 'package:flutter/foundation.dart';

import '../../../data/repositories/social_repository.dart';
import '../../../domain/models/mystery_drop.dart';
import '../../../domain/models/user_profile.dart';

enum FeedFilterMode {
  all,
  veiledOnly,
  unveiledOnly,
  confessionsOnly;

  String get label => switch (this) {
        FeedFilterMode.all => 'All Drops',
        FeedFilterMode.veiledOnly => 'Still Veiled',
        FeedFilterMode.unveiledOnly => 'Unveiled',
        FeedFilterMode.confessionsOnly => 'Confessions',
      };
}

/// ViewModel managing the Mystery Reveal Circle Feed & Story Viewer interactions.
class MysteryFeedViewModel extends ChangeNotifier {
  MysteryFeedViewModel({required SocialRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepositoryChanged);
  }

  final SocialRepository _repository;
  FeedFilterMode _filterMode = FeedFilterMode.all;
  String? _selectedAuthorFilterId;

  FeedFilterMode get filterMode => _filterMode;
  String? get selectedAuthorFilterId => _selectedAuthorFilterId;

  UserProfile get currentUser => _repository.currentUser;
  List<UserProfile> get friends => _repository.friends;
  int get pendingVeilsCount => _repository.pendingVeilsCount;

  List<MysteryDrop> get filteredDrops {
    return _repository.drops.where((drop) {
      if (_selectedAuthorFilterId != null &&
          drop.authorId != _selectedAuthorFilterId) {
        return false;
      }
      return switch (_filterMode) {
        FeedFilterMode.all => true,
        FeedFilterMode.veiledOnly => !drop.isUnlocked,
        FeedFilterMode.unveiledOnly => drop.isUnlocked,
        FeedFilterMode.confessionsOnly => drop.isAnonymous,
      };
    }).toList();
  }

  void setFilterMode(FeedFilterMode mode) {
    if (_filterMode == mode) return;
    _filterMode = mode;
    notifyListeners();
  }

  void toggleAuthorFilter(String? authorId) {
    _selectedAuthorFilterId =
        _selectedAuthorFilterId == authorId ? null : authorId;
    notifyListeners();
  }

  Future<GuessAttemptResult> guessClue(String dropId, int optionIndex) {
    return _repository.attemptClueGuess(
      dropId: dropId,
      optionIndex: optionIndex,
    );
  }

  Future<bool> reactToDrop(String dropId, String emoji) {
    return _repository.reactToDrop(dropId: dropId, emoji: emoji);
  }

  Future<void> unlockInstant(String dropId) {
    return _repository.unlockInstantDrop(dropId);
  }

  Future<void> burnTimedDrop(String dropId) {
    return _repository.burnTimedDrop(dropId);
  }

  List<MysteryDrop> dropsForAuthor(String authorId) {
    return _repository.drops.where((d) => d.authorId == authorId).toList();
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
