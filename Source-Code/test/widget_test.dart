import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/app.dart';

void main() {
  testWidgets('Servixa shell renders bottom navigation tabs', (tester) async {
    await tester.pumpWidget(const ServixaApp(bypassAuthForPreview: true));
    expect(find.text('Servixa'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
