import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servixa/app.dart';
import 'package:servixa/providers/auth_provider.dart';
import 'package:servixa/providers/notification_provider.dart';
import 'package:servixa/providers/request_provider.dart';
import 'package:servixa/repositories/local_auth_repository.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/screens/about_screen.dart';
import 'package:servixa/screens/explore_screen.dart';
import 'package:servixa/screens/help_screen.dart';
import 'package:servixa/screens/login_screen.dart';
import 'package:servixa/screens/onboarding_screen.dart';
import 'package:servixa/screens/profile_screen.dart';
import 'package:servixa/screens/request_form_screen.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/seed_data_service.dart';

void main() {
  late LocalStorageService storage;
  late AuthProvider authProvider;
  late RequestProvider requestProvider;
  late NotificationProvider notificationProvider;

  setUp(() async {
    storage = LocalStorageService(backend: MemoryStorageBackend());
    authProvider = AuthProvider(repository: LocalAuthRepository(storage: storage));
    final reqRepo = LocalServiceRequestRepository(storage: storage);
    requestProvider = RequestProvider(repository: reqRepo);
    notificationProvider = NotificationProvider(repository: reqRepo);
    await authProvider.initialize();
  });

  testWidgets('Onboarding advances slides and finishes via Skip', (tester) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(onFinish: () => finished = true)),
    );

    expect(find.text('Post local service requests'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Collaborate with neighbors'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
  });

  testWidgets('Login validates fields and signs in with demo credentials', (tester) async {
    var authed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authProvider: authProvider,
          onAuthenticated: () => authed = true,
        ),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter an email address'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'maya@servixa.local');
    await tester.enterText(find.byType(TextFormField).at(1), SeedDataService.demoPassword);
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(authed, isTrue);
    expect(authProvider.isAuthenticated, isTrue);
  });

  testWidgets('Dashboard renders branding, live KPI cards, and categories', (tester) async {
    await tester.runAsync(() async {
      await authProvider.login(email: 'maya@servixa.local', password: SeedDataService.demoPassword);
      await requestProvider.loadAll(userId: authProvider.currentUser!.id);
      await notificationProvider.refresh();
    });

    await tester.pumpWidget(
      ServixaApp(
        authProvider: authProvider,
        requestProvider: requestProvider,
        notificationProvider: notificationProvider,
      ),
    );
    await tester.pump();

    expect(find.text('Servixa'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Urgent highlights'), findsOneWidget);
    expect(find.text('Open'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Resolved'), findsWidgets);
  });

  testWidgets('Explore search filters requests and shows empty state', (tester) async {
    await tester.runAsync(() async {
      await requestProvider.loadAll(userId: 'u_maya');
    });

    await tester.pumpWidget(
      MaterialApp(home: ExploreScreen(requestProvider: requestProvider)),
    );
    await tester.pump();

    expect(find.text('Kitchen sink slow leak repair'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'router');
    await tester.pump();
    expect(find.text('Home Wi-Fi router mesh setup'), findsOneWidget);
    expect(find.text('Kitchen sink slow leak repair'), findsNothing);

    await tester.enterText(find.byType(TextField), 'xyznonexistent');
    await tester.pump();
    expect(find.text('No matching requests found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.text('Kitchen sink slow leak repair'), findsOneWidget);
  });

  testWidgets('RequestFormScreen validates required fields before submit', (tester) async {
    await tester.runAsync(() async {
      await authProvider.login(email: 'maya@servixa.local', password: SeedDataService.demoPassword);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: RequestFormScreen(
          authProvider: authProvider,
          requestProvider: requestProvider,
        ),
      ),
    );
    await tester.pump();

    final submitBtn = find.text('Post request');
    await tester.scrollUntilVisible(submitBtn, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(submitBtn);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Enter a request title'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Enter a request title'), findsOneWidget);
    expect(find.text('Enter a description'), findsOneWidget);
  });

  testWidgets('Profile screen switches theme mode and opens Help/About', (tester) async {
    await tester.runAsync(() async {
      await authProvider.login(email: 'maya@servixa.local', password: SeedDataService.demoPassword);
      await requestProvider.loadAll(userId: authProvider.currentUser!.id);
    });
    ThemeMode currentMode = ThemeMode.system;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => MaterialApp(
          home: ProfileScreen(
            authProvider: authProvider,
            requestProvider: requestProvider,
            themeMode: currentMode,
            onThemeModeChanged: (mode) => setState(() => currentMode = mode),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Maya Rao'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(currentMode, ThemeMode.dark);

    final helpTile = find.text('Help & FAQ');
    await tester.scrollUntilVisible(helpTile, 250, scrollable: find.byType(Scrollable).first);
    await tester.tap(helpTile);
    await tester.pumpAndSettle();
    expect(find.byType(HelpScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final aboutTile = find.text('About Servixa');
    await tester.scrollUntilVisible(aboutTile, 250, scrollable: find.byType(Scrollable).first);
    await tester.tap(aboutTile);
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsOneWidget);
  });
}
