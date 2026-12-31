import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/app.dart';
import 'package:servixa/providers/notification_provider.dart';
import 'package:servixa/providers/request_provider.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';

void main() {
  testWidgets('Servixa main shell renders all five navigation tabs', (tester) async {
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
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Activity'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}
