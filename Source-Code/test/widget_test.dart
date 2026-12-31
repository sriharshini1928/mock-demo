import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/rainwater_controller.dart';
import 'package:rainwater_calculator/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App shell renders navigation tabs and switches screens', (tester) async {
    final controller = RainwaterController(storageService: StorageService());
    await controller.load();

    await tester.pumpWidget(RainWaterApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('Rainwater calculator'), findsOneWidget);
    expect(find.text('Save calculation'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No saved calculations'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Water guide'), findsOneWidget);
    expect(find.text('Tips'), findsOneWidget);
  });
}
