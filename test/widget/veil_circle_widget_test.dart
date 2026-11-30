import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veil_circle/data/repositories/social_repository.dart';
import 'package:veil_circle/data/services/media_picker_service.dart';
import 'package:veil_circle/data/services/snap_camera_service.dart';
import 'package:veil_circle/data/services/social_backend_service.dart';
import 'package:veil_circle/domain/models/app_snapshot.dart';
import 'package:veil_circle/domain/models/circle_thread.dart';
import 'package:veil_circle/domain/models/mystery_drop.dart';
import 'package:veil_circle/domain/models/reel_item.dart';
import 'package:veil_circle/main.dart';
import 'package:veil_circle/ui/features/create_drop/create_drop_screen.dart';

class _FakeStorage implements SocialStorageService {
  AppSnapshot? _snapshot;

  @override
  Future<void> clearSnapshot() async => _snapshot = null;

  @override
  Future<AppSnapshot?> loadSnapshot() async => _snapshot;

  @override
  Future<({String anonKey, String url})> loadSupabaseCredentials() async =>
      (url: '', anonKey: '');

  @override
  Future<void> saveSnapshot(AppSnapshot snapshot) async => _snapshot = snapshot;

  @override
  Future<void> saveSupabaseCredentials(String url, String anonKey) async {}
}

class _FakeCloud implements CloudBackendService {
  @override
  String? get activeProjectUrl => null;

  @override
  bool get isConfigured => false;

  @override
  Future<List<CircleThread>> fetchRemoteCircles() async => <CircleThread>[];

  @override
  Future<List<MysteryDrop>> fetchRemoteDrops() async => <MysteryDrop>[];

  @override
  Future<List<ReelItem>> fetchRemoteReels() async => <ReelItem>[];

  @override
  Future<bool> initialize({
    required String url,
    required String anonKey,
  }) async =>
      false;

  @override
  Future<void> postReelComment(String reelId, ReelComment comment) async {}

  @override
  Future<void> publishDrop(MysteryDrop drop) async {}

  @override
  Future<void> publishReel(ReelItem reel) async {}

  @override
  Future<void> recordDropReaction(String dropId, String emoji) async {}

  @override
  Future<void> recordDropUnlock(String dropId, String via) async {}

  @override
  Future<void> sendWhisper(String circleId, WhisperMessage message) async {}

  @override
  Future<BackendAuthResult> signIn({
    required String email,
    required String password,
  }) async =>
      const BackendAuthResult(success: false);

  @override
  Future<void> signOut() async {}

  @override
  Future<BackendAuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async =>
      const BackendAuthResult(success: false);

  @override
  Future<void> toggleReelLike(String reelId, bool liked) async {}
}

class _FakeMediaPicker implements MediaPickerService {
  @override
  Future<String?> captureImageFromCamera() async => null;

  @override
  Future<String?> pickImageFromGallery() async => null;
}

class _FakeSnapCameraService implements SnapCameraService {
  @override
  Future<List<CameraDescription>> getAvailableCameras() async =>
      <CameraDescription>[];
}

void main() {
  testWidgets(
      'VeilCircle onboarding -> demo feed -> unveil clue -> reels & create flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = SocialRepository(
      storageService: _FakeStorage(),
      cloudService: _FakeCloud(),
    );
    await repository.initialize();

    await tester.pumpWidget(
      VeilCircleApp(
        repository: repository,
        mediaPicker: _FakeMediaPicker(),
        cameraService: _FakeSnapCameraService(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Onboarding screen is shown first
    expect(find.text('VeilCircle'), findsOneWidget);
    expect(find.byKey(const Key('enter_demo_btn')), findsOneWidget);

    // 2. Tap Enter Instant Demo Mode
    await tester.tap(find.byKey(const Key('enter_demo_btn')));
    await tester.pumpAndSettle();

    // 3. Mystery Feed renders with Zoya's veiled drop and clue choice
    expect(find.text('Marine Drive Chai Tapri'), findsOneWidget);

    // 4. Guess the right clue on drop_1 to unlock it
    await tester.tap(find.text('Marine Drive Chai Tapri'));
    await tester.pumpAndSettle();

    expect(find.text('UNVEILED'), findsOneWidget);
    expect(
      find.textContaining('3:00 AM Marine Drive kulhad chai'),
      findsOneWidget,
    );

    // 5. Switch to Reels tab and unveil the Mystery Spoiler
    await tester.tap(find.text('Reels'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Circle Reels'), findsOneWidget);
    expect(find.text('Tap to Unveil Twist'), findsOneWidget);

    await tester.tap(find.text('Tap to Unveil Twist'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Tap to Unveil Twist'), findsNothing);

    // 6. Open Create Drop studio and publish a new Mystery Snap
    await tester.tap(find.byKey(const Key('nav_create_drop')));
    await tester.pumpAndSettle();

    final createScroll = find.descendant(
      of: find.byType(CreateDropScreen),
      matching: find.byType(SingleChildScrollView),
    );
    await tester.drag(createScroll, const Offset(0, -180));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('teaser_input')),
      'Secret late night spot!',
    );
    await tester.enterText(
      find.byKey(const Key('revealed_input')),
      'Rooftop terrace under fairy lights!',
    );

    await tester.drag(createScroll, const Offset(0, -600));
    await tester.pump(const Duration(seconds: 5));
    await tester.drag(createScroll, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('publish_drop_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('publish_drop_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Secret late night spot!'), findsOneWidget);

    // 7. Open Live Snap Camera Studio, apply Noir B&W filter, and send timed snap
    await tester.tap(find.byKey(const Key('open_snap_camera_btn')));
    await tester.pumpAndSettle();

    expect(find.text('STUDIO LENS • Cyber Neon'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(-220, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Noir B&W'));
    await tester.pumpAndSettle();
    expect(find.text('STUDIO LENS • Noir B&W'), findsOneWidget);

    await tester.tap(find.byKey(const Key('snap_shutter_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('snap_overlay_input')),
      'Midnight Vibe!',
    );
    await tester.tap(find.byKey(const Key('send_snap_btn')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('5s View-Once Bomb Snap (Noir B&W filter)'),
      findsOneWidget,
    );

    // 8. Visit Circles (Vibe Radar + Ghost Mode) and Profile tabs
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Circles'));
    await tester.pumpAndSettle();
    expect(find.text('Vibe Radar'), findsOneWidget);
    expect(find.text('Streak Leaderboard'), findsOneWidget);
    expect(find.text('Chai & Midnight'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Identity'), findsOneWidget);
    expect(find.text('Instant Demo Mode (Local Sync)'), findsOneWidget);
  });
}
