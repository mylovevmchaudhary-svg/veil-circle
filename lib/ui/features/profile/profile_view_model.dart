import 'package:flutter/foundation.dart';

import '../../../data/repositories/social_repository.dart';
import '../../../data/services/social_backend_service.dart';
import '../../../domain/models/mystery_drop.dart';
import '../../../domain/models/reel_item.dart';
import '../../../domain/models/user_profile.dart';

/// ViewModel managing user stats, Unveiled Vault, Mood Badge, and Supabase config.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required SocialRepository repository})
      : _repository = repository {
    _repository.addListener(_onRepositoryChanged);
  }

  final SocialRepository _repository;
  int _selectedTab = 0;

  int get selectedTab => _selectedTab;
  UserProfile get user => _repository.currentUser;
  bool get isDemoMode => _repository.isDemoMode;
  bool get isCloudConnected => _repository.isCloudConnected;
  String get supabaseUrl => _repository.supabaseUrl;
  String get supabaseAnonKey => _repository.supabaseAnonKey;

  List<MysteryDrop> get unlockedVault =>
      _repository.drops.where((d) => d.isUnlocked).toList();

  List<MysteryDrop> get myDrops =>
      _repository.drops.where((d) => d.authorId == user.id).toList();

  List<ReelItem> get savedReels =>
      _repository.reels.where((r) => r.isSaved).toList();

  void setSelectedTab(int tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  Future<void> updateMood(String mood) {
    return _repository.updateMoodBadge(mood);
  }

  Future<BackendAuthResult> configureSupabase({
    required String url,
    required String anonKey,
  }) {
    return _repository.configureSupabase(url: url, anonKey: anonKey);
  }

  Future<void> resetDemoData() {
    return _repository.resetDemoData();
  }

  Future<void> signOut() {
    return _repository.signOut();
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
