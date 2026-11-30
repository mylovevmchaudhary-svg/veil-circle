import 'package:flutter/foundation.dart';

import '../../../data/repositories/social_repository.dart';
import '../../../data/services/media_picker_service.dart';
import '../../../domain/models/circle_thread.dart';
import '../../../domain/models/mystery_drop.dart';

enum CreateContentMode {
  mysteryDrop,
  shortReel,
}

/// ViewModel powering the Create Mystery Snap / Short Reel studio.
class CreateDropViewModel extends ChangeNotifier {
  CreateDropViewModel({
    required SocialRepository repository,
    required MediaPickerService mediaPicker,
  })  : _repository = repository,
        _mediaPicker = mediaPicker;

  final SocialRepository _repository;
  final MediaPickerService _mediaPicker;

  CreateContentMode _mode = CreateContentMode.mysteryDrop;
  VeilStyle _veilStyle = VeilStyle.frostedBlur;
  UnlockRule _unlockRule = UnlockRule.guessClue;
  DropThemePreset _themePreset = DropThemePreset.midnightNeon;
  bool _isAnonymous = false;
  bool _hasMysterySpoiler = true;
  bool _previewVeiled = true;
  int _correctOptionIndex = 0;
  String? _selectedCircleId;
  String? _localImagePath;
  bool _isSubmitting = false;

  CreateContentMode get mode => _mode;
  VeilStyle get veilStyle => _veilStyle;
  UnlockRule get unlockRule => _unlockRule;
  DropThemePreset get themePreset => _themePreset;
  bool get isAnonymous => _isAnonymous;
  bool get hasMysterySpoiler => _hasMysterySpoiler;
  bool get previewVeiled => _previewVeiled;
  int get correctOptionIndex => _correctOptionIndex;
  String? get localImagePath => _localImagePath;
  bool get isSubmitting => _isSubmitting;

  List<CircleThread> get circles => _repository.circles;
  String get selectedCircleId =>
      _selectedCircleId ??
      (_repository.circles.isNotEmpty ? _repository.circles.first.id : 'c1');

  void setMode(CreateContentMode mode) {
    _mode = mode;
    notifyListeners();
  }

  void setVeilStyle(VeilStyle style) {
    _veilStyle = style;
    notifyListeners();
  }

  void setUnlockRule(UnlockRule rule) {
    _unlockRule = rule;
    notifyListeners();
  }

  void setThemePreset(DropThemePreset preset) {
    _themePreset = preset;
    notifyListeners();
  }

  void setAnonymous(bool value) {
    _isAnonymous = value;
    notifyListeners();
  }

  void setHasMysterySpoiler(bool value) {
    _hasMysterySpoiler = value;
    notifyListeners();
  }

  void togglePreviewVeil() {
    _previewVeiled = !_previewVeiled;
    notifyListeners();
  }

  void setCorrectOptionIndex(int index) {
    _correctOptionIndex = index;
    notifyListeners();
  }

  void setSelectedCircleId(String id) {
    _selectedCircleId = id;
    notifyListeners();
  }

  Future<void> pickFromGallery() async {
    final path = await _mediaPicker.pickImageFromGallery();
    if (path != null) {
      _localImagePath = path;
      notifyListeners();
    }
  }

  Future<void> captureFromCamera() async {
    final path = await _mediaPicker.captureImageFromCamera();
    if (path != null) {
      _localImagePath = path;
      notifyListeners();
    }
  }

  void clearPickedImage() {
    _localImagePath = null;
    notifyListeners();
  }

  Future<bool> publishDrop({
    required String teaserPrompt,
    required String revealedCaption,
    required String clueHint,
    required List<String> clueOptions,
    required String sceneTag,
  }) async {
    if (teaserPrompt.trim().isEmpty || revealedCaption.trim().isEmpty) {
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final cleanOptions = clueOptions
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final safeCorrectIndex = cleanOptions.isEmpty
          ? 0
          : _correctOptionIndex.clamp(0, cleanOptions.length - 1);

      await _repository.createMysteryDrop(
        teaserPrompt: teaserPrompt,
        revealedCaption: revealedCaption,
        clueHint: clueHint,
        clueOptions: _unlockRule == UnlockRule.guessClue
            ? (cleanOptions.isEmpty
                ? <String>['Secret Spot', 'Rooftop', 'Corner Chai']
                : cleanOptions)
            : const <String>[],
        correctOptionIndex: safeCorrectIndex,
        veilStyle: _veilStyle,
        unlockRule: _unlockRule,
        themePreset: _themePreset,
        isAnonymous: _isAnonymous,
        circleId: selectedCircleId,
        sceneTag: sceneTag,
        localImagePath: _localImagePath,
      );
      _localImagePath = null;
      return true;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> publishReel({
    required String title,
    required String caption,
    required String audioTrack,
    required String circleTag,
    required String spoilerPrompt,
  }) async {
    if (title.trim().isEmpty) {
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.createReel(
        title: title,
        caption: caption.trim().isEmpty ? title : caption,
        audioTrack: audioTrack,
        circleTag: circleTag,
        themePreset: _themePreset,
        hasMysterySpoiler: _hasMysterySpoiler,
        spoilerPrompt: spoilerPrompt,
        localImagePath: _localImagePath,
      );
      _localImagePath = null;
      return true;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
