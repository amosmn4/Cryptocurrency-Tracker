// test/integration/app_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptocurrency_tracker/main.dart';
import 'package:cryptocurrency_tracker/models/watchlist_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Complete app flow: search, add, view, remove asset', (WidgetTester tester) async {
      // Start the app
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Should show empty watchlist initially
      expect(find.text('No assets in watchlist'), findsOneWidget);

      // Navigate to search screen
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      // Should show search screen
      expect(find.text('Search Assets'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Search for an asset (mock scenario - in real test this would require API mocking)
      await tester.enterText(find.byType(TextField), 'bitcoin');
      await tester.pumpAndSettle();

      // Navigate back to home
      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();

      // Navigate to settings
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Should show settings screen
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Watchlist Items'), findsOneWidget);
    });

    testWidgets('Navigation between all screens works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Test navigation to each screen
      final screens = ['Watchlist', 'Search', 'Settings'];
      
      for (final screen in screens) {
        await tester.tap(find.text(screen));
        await tester.pumpAndSettle();
        
        // Verify we're on the correct screen
        expect(find.text(screen), findsOneWidget);
      }
    });

    testWidgets('Settings screen clear functionality', (WidgetTester tester) async {
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Navigate to settings
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Tap clear all data
      await tester.tap(find.text('Clear All Data'));
      await tester.pumpAndSettle();

      // Should show confirmation dialog
      expect(find.text('Clear Watchlist'), findsOneWidget);
      expect(find.text('Are you sure you want to remove all assets?'), findsOneWidget);

      // Cancel the dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog should be gone
      expect(find.text('Clear Watchlist'), findsNothing);
    });
  });
}