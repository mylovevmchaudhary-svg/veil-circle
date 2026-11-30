import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/social_repository.dart';
import 'data/services/local_demo_service.dart';
import 'data/services/media_picker_service.dart';
import 'data/services/snap_camera_service.dart';
import 'data/services/supabase_service.dart';
import 'ui/core/widgets/app_shell.dart';
import 'ui/core/widgets/veil_widgets.dart';
import 'ui/features/auth/onboarding_screen.dart';
import 'ui/features/circles/circles_screen.dart';
import 'ui/features/circles/circles_view_model.dart';
import 'ui/features/create_drop/create_drop_screen.dart';
import 'ui/features/create_drop/create_drop_view_model.dart';
import 'ui/features/mystery_feed/mystery_feed_screen.dart';
import 'ui/features/mystery_feed/mystery_feed_view_model.dart';
import 'ui/features/profile/profile_screen.dart';
import 'ui/features/profile/profile_view_model.dart';
import 'ui/features/reels/reels_screen.dart';
import 'ui/features/reels/reels_view_model.dart';
import 'ui/features/snap_camera/snap_camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bgDeep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final repository = SocialRepository(
    storageService: SharedPreferencesStorageService(),
    cloudService: SupabaseSocialBackendService(),
  );
  await repository.initialize();

  runApp(
    VeilCircleApp(
      repository: repository,
      mediaPicker: DeviceMediaPickerService(),
      cameraService: const DeviceSnapCameraService(),
    ),
  );
}

class VeilCircleApp extends StatefulWidget {
  const VeilCircleApp({
    super.key,
    required this.repository,
    required this.mediaPicker,
    this.cameraService = const DeviceSnapCameraService(),
    this.initialTabIndex = 0,
  });

  final SocialRepository repository;
  final MediaPickerService mediaPicker;
  final SnapCameraService cameraService;
  final int initialTabIndex;

  @override
  State<VeilCircleApp> createState() => _VeilCircleAppState();
}

class _VeilCircleAppState extends State<VeilCircleApp> {
  late int _currentTabIndex;
  late final MysteryFeedViewModel _feedVm;
  late final ReelsViewModel _reelsVm;
  late final CreateDropViewModel _createVm;
  late final CirclesViewModel _circlesVm;
  late final ProfileViewModel _profileVm;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialTabIndex.clamp(0, 4);
    _feedVm = MysteryFeedViewModel(repository: widget.repository);
    _reelsVm = ReelsViewModel(repository: widget.repository);
    _createVm = CreateDropViewModel(
      repository: widget.repository,
      mediaPicker: widget.mediaPicker,
    );
    _circlesVm = CirclesViewModel(repository: widget.repository);
    _profileVm = ProfileViewModel(repository: widget.repository);
  }

  void _selectTab(int index) {
    if (index < 0 || index > 4 || index == _currentTabIndex) return;
    setState(() => _currentTabIndex = index);
  }

  void _openCreateStudio({CreateContentMode mode = CreateContentMode.mysteryDrop}) {
    _createVm.setMode(mode);
    _selectTab(2);
  }

  Future<void> _openSnapCamera(BuildContext innerContext) async {
    ScaffoldMessenger.of(innerContext).clearSnackBars();
    final sent = await Navigator.of(innerContext).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SnapCameraScreen(
          repository: widget.repository,
          cameraService: widget.cameraService,
        ),
      ),
    );
    if (sent == true && mounted) {
      _selectTab(0);
      if (innerContext.mounted) {
        ScaffoldMessenger.of(innerContext).showSnackBar(
          const SnackBar(
            content: Text('Snap sent to Circle! Streak +1 & +40 Aura 🔥'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _feedVm.dispose();
    _reelsVm.dispose();
    _createVm.dispose();
    _circlesVm.dispose();
    _profileVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildDarkTheme(),
      home: ListenableBuilder(
        listenable: widget.repository,
        builder: (BuildContext context, _) {
          if (!widget.repository.isInitialized) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    VeilBrandEmblem(size: 72),
                    SizedBox(height: 16),
                    CircularProgressIndicator(color: AppColors.veilPurple),
                  ],
                ),
              ),
            );
          }

          if (!widget.repository.isAuthenticated) {
            return OnboardingScreen(repository: widget.repository);
          }

          return AppShell(
            repository: widget.repository,
            currentIndex: _currentTabIndex,
            onSelectTab: _selectTab,
            pages: <Widget>[
              MysteryFeedScreen(
                viewModel: _feedVm,
                onCreateTap: () => _openCreateStudio(),
                onOpenCamera: () => _openSnapCamera(context),
              ),
              ReelsScreen(
                viewModel: _reelsVm,
                isActive: _currentTabIndex == 1,
                onCreateReelTap: () =>
                    _openCreateStudio(mode: CreateContentMode.shortReel),
              ),
              CreateDropScreen(
                viewModel: _createVm,
                onPublishedDrop: () => _selectTab(0),
                onPublishedReel: () => _selectTab(1),
                onOpenCamera: () => _openSnapCamera(context),
              ),
              CirclesScreen(viewModel: _circlesVm),
              ProfileScreen(viewModel: _profileVm),
            ],
          );
        },
      ),
    );
  }
}
