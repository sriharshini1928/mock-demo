import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/app.dart';
import 'package:servixa/providers/notification_provider.dart';
import 'package:servixa/providers/request_provider.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';

void main() {
  testWidgets('Servixa main shell renders and navigates across all five tabs', (tester) async {
    final storage = LocalStorageService(backend: MemoryStorageBackend());
    final repo = LocalServiceRequestRepository(storage: storage);
    final reqProvider = RequestProvider(repository: repo);
    final noteProvider = NotificationProvider(repository: repo);

    await tester.pumpWidget(
      ServixaApp(
        requestProvider: reqProvider,
        notificationProvider: noteProvider,
        bypassAuthForPreview: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Servixa'), findsOneWidget);
    expect(find.text('Open'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Resolved'), findsWidgets);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsWidgets);

    await tester.tap(find.text('Create').last);
    await tester.pumpAndSettle();
    expect(find.text('Create request'), findsOneWidget);

    await tester.tap(find.text('Activity').last);
    await tester.pumpAndSettle();
    expect(find.text('Activity'), findsWidgets);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
