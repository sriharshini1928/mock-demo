import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/request_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

class ServixaApp extends StatefulWidget {
  const ServixaApp({
    super.key,
    this.authProvider,
    this.requestProvider,
    this.notificationProvider,
    this.bypassAuthForPreview = false,
  });

  final AuthProvider? authProvider;
  final RequestProvider? requestProvider;
  final NotificationProvider? notificationProvider;
  final bool bypassAuthForPreview;

  @override
  State<ServixaApp> createState() => _ServixaAppState();
}

class _ServixaAppState extends State<ServixaApp> {
  late final AuthProvider _authProvider;
  late final RequestProvider _requestProvider;
  late final NotificationProvider _notificationProvider;
  late final bool _ownsAuth;
  late final bool _ownsRequest;
  late final bool _ownsNote;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _ownsAuth = widget.authProvider == null;
    _ownsRequest = widget.requestProvider == null;
    _ownsNote = widget.notificationProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _requestProvider = widget.requestProvider ?? RequestProvider();
    _notificationProvider = widget.notificationProvider ?? NotificationProvider();

    if (!widget.bypassAuthForPreview && !_authProvider.isInitialized) {
      _authProvider.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsAuth) _authProvider.dispose();
    if (_ownsRequest) _requestProvider.dispose();
    if (_ownsNote) _notificationProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _authProvider,
      builder: (context, _) {
        Widget home;
        if (widget.bypassAuthForPreview || _authProvider.isAuthenticated) {
          home = MainShellScreen(
            authProvider: _authProvider,
            requestProvider: _requestProvider,
            notificationProvider: _notificationProvider,
            themeMode: _themeMode,
            onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
          );
        } else if (!_authProvider.isInitialized) {
          home = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (!_authProvider.hasSeenOnboarding) {
          home = OnboardingScreen(
            onFinish: _authProvider.completeOnboarding,
          );
        } else {
          home = LoginScreen(
            authProvider: _authProvider,
            onAuthenticated: () {
              final uid = _authProvider.currentUser?.id ?? 'u_maya';
              _requestProvider.loadAll(userId: uid);
              _notificationProvider.refresh();
            },
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeMode,
          home: home,
        );
      },
    );
  }
}
