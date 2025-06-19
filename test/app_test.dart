import 'package:flutter_test/flutter_test.dart';
import 'package:gct_support/main.dart';

void main() {
  group('GCT Support App Tests', () {
    testWidgets('App should compile and start', (WidgetTester tester) async {
      // Test simple pour vérifier que l'app compile et démarre
      await tester.pumpWidget(const GCTSupportApp());

      // Attendre un court moment pour l'initialisation
      await tester.pump(const Duration(seconds: 1));

      // Vérifier qu'il n'y a pas d'erreur de compilation
      expect(find.byType(GCTSupportApp), findsOneWidget);
    });
  });
}
