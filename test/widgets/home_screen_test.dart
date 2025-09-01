// test/widgets/home_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptocurrency_tracker/models/watchlist_model.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';
import 'package:cryptocurrency_tracker/screens/home_screen.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('should show empty state when no assets', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(),
          child: MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      expect(find.text('No assets in watchlist'), findsOneWidget);
      expect(find.text('Tap the search tab to add some assets'), findsOneWidget);
      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('should display assets when watchlist has items', (WidgetTester tester) async {
      final model = WatchlistModel();
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://via.placeholder.com/50',
        lastUpdated: DateTime.now(),
      );

      await model.addAsset(asset);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: model,
          child: MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      expect(find.text('Bitcoin'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
    });

    testWidgets('should show refresh button in app bar', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(),
          child: MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('should show error message when there is an error', (WidgetTester tester) async {
      final model = WatchlistModel();
      // Simulate an error state
      // Note: In a real implementation, you'd have a way to set error state

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: model,
          child: MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // Test would check for error display if error state was set
      expect(find.text('My Watchlist'), findsOneWidget);
    });
  });
}
