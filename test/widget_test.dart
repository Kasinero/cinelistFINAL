import 'package:cinelist/firebase_options.dart';
import 'package:cinelist/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows Firebase setup screen before configuration', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    if (DefaultFirebaseOptions.isConfigured) {
      expect(find.text('CineList'), findsOneWidget);
      return;
    }

    expect(find.text('Firebase ainda nao configurado'), findsOneWidget);
    expect(
      find.textContaining('flutterfire configure'),
      findsAtLeastNWidgets(1),
    );
  });
}
