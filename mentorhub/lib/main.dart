import 'package:flutter/material.dart';

import 'core/api/api_client.dart';
import 'core/config/app_config.dart';
import 'core/storage/file_cache_storage.dart';
import 'core/storage/prefs_storage.dart';
import 'core/storage/secure_token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/state_views.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/mentors/data/fake_mentors_repository.dart';
import 'features/mentors/data/mentors_repository_impl.dart';
import 'features/mentors/domain/mentor.dart';
import 'features/mentors/domain/mentors_repository.dart';
import 'features/mentors/presentation/mentors_controller.dart';
import 'features/mentors/presentation/mentors_list_screen.dart';
import 'features/sessions/data/fake_sessions_repository.dart';
import 'features/sessions/data/sessions_repository_impl.dart';
import 'features/sessions/domain/sessions_repository.dart';
import 'features/sessions/presentation/sessions_controller.dart';
import 'features/sessions/presentation/sessions_list_screen.dart';
import 'features/settings/presentation/settings_controller.dart';
import 'features/settings/presentation/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final tokenStorage = SecureTokenStorage();
  final prefsStorage = PrefsStorage();
  final fileCache = FileCacheStorage();
  final apiClient = ApiClient();

  final AuthRepository authRepository = AppConfig.useFakes
      ? FakeAuthRepository(tokenStorage: tokenStorage)
      : AuthRepositoryImpl(
    apiClient: apiClient,
    tokenStorage: tokenStorage,
    loginUri: Uri.parse('${AppConfig.catalogueBaseUrl}/auth/login'),
  );

  final MentorsRepository mentorsRepository = AppConfig.useFakes
      ? FakeMentorsRepository()
      : MentorsRepositoryImpl(
    apiClient: apiClient,
    cacheStorage: fileCache,
    baseUri: Uri.parse(AppConfig.catalogueBaseUrl),
  );

  final SessionsRepository sessionsRepository = AppConfig.useFakes
      ? FakeSessionsRepository()
      : SessionsRepositoryImpl(
    apiClient: apiClient,
    baseUri: Uri.parse(AppConfig.collectionBaseUrl),
  );

  runApp(
    MentorHubApp(
      authRepository: authRepository,
      mentorsRepository: mentorsRepository,
      sessionsRepository: sessionsRepository,
      prefsStorage: prefsStorage,
      fileCache: fileCache,
    ),
  );
}

class MentorHubApp extends StatefulWidget {
  final AuthRepository authRepository;
  final MentorsRepository mentorsRepository;
  final SessionsRepository sessionsRepository;
  final PrefsStorage prefsStorage;
  final FileCacheStorage fileCache;

  const MentorHubApp({
    super.key,
    required this.authRepository,
    required this.mentorsRepository,
    required this.sessionsRepository,
    required this.prefsStorage,
    required this.fileCache,
  });

  @override
  State<MentorHubApp> createState() => _MentorHubAppState();
}

class _MentorHubAppState extends State<MentorHubApp> {
  late final AuthController _authController;
  late final MentorsController _mentorsController;
  late final SessionsController _sessionsController;
  late final SettingsController _settingsController;

  int _tabIndex = 0;
  int? _preselectedMentorId;
  bool _loadedAuthedData = false;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(repository: widget.authRepository);
    _settingsController = SettingsController(prefsStorage: widget.prefsStorage);
    _mentorsController = MentorsController(
      repository: widget.mentorsRepository,
      prefsStorage: widget.prefsStorage,
      onUnauthorized: _authController.handleUnauthorized,
    );
    _sessionsController = SessionsController(
      repository: widget.sessionsRepository,
      onUnauthorized: _authController.handleUnauthorized,
    );

    _authController.addListener(_onAuthChanged);
    _settingsController.init();
    _authController.checkSession();
  }

  void _onAuthChanged() {
    if (_authController.isAuthenticated && !_loadedAuthedData) {
      _loadedAuthedData = true;
      _mentorsController.init().then((_) {
        _sessionsController.updateAvailableMentors(_mentorsController.visibleMentors);
      });
      _sessionsController.loadSessions();
    } else if (!_authController.isAuthenticated) {
      _loadedAuthedData = false;
      _tabIndex = 0;
    }
  }

  void _handleBookMentor(Mentor mentor) {
    _sessionsController.updateAvailableMentors(_mentorsController.visibleMentors);
    setState(() {
      _preselectedMentorId = mentor.id;
      _tabIndex = 1;
    });
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChanged);
    _authController.dispose();
    _mentorsController.dispose();
    _sessionsController.dispose();
    _settingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _authController,
        _mentorsController,
        _sessionsController,
        _settingsController,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'MentorHub',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _settingsController.themeMode,
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    switch (_authController.status) {
      case AuthStatus.checking:
        return const Scaffold(body: LoadingStateView());
      case AuthStatus.unauthenticated:
      case AuthStatus.authenticating:
        return LoginScreen(controller: _authController);
      case AuthStatus.authenticated:
        return _buildMainShell();
    }
  }

  Widget _buildMainShell() {
    final titles = ['Mentors', 'My Sessions', 'Settings'];
    final pages = [
      MentorsListScreen(
        controller: _mentorsController,
        onBookMentor: _handleBookMentor,
      ),
      SessionsListScreen(
        controller: _sessionsController,
        mentors: _mentorsController.visibleMentors,
        preselectedMentorId: _preselectedMentorId,
        onConsumePreselectedMentor: () => _preselectedMentorId = null,
      ),
      SettingsScreen(
        controller: _settingsController,
        onClearCache: () => widget.fileCache.clear('mentors_catalogue'),
        onLogout: _authController.logout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[_tabIndex])),
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          if (index == 1) {
            _sessionsController.updateAvailableMentors(_mentorsController.visibleMentors);
          }
          setState(() => _tabIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Mentors'),
          NavigationDestination(icon: Icon(Icons.event_note), label: 'Sessions'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}