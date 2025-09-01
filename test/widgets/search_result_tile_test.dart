// test/widgets/search_result_tile_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';
import 'package:cryptocurrency_tracker/screens/search_screen.dart';

void main() {
  group('SearchResultTile Widget Tests', () {
    late Asset testAsset;

    setUp(() {
      testAsset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://via.placeholder.com/50',
        lastUpdated: DateTime.now(),
      );
    });

    testWidgets('should display search result information', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchResultTile(
              asset: testAsset,
              isInWatchlist: false,
              onToggle: () {},
            ),
          ),
        ),
      );

      expect(find.text('Bitcoin'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
      expect(find.text('\$45000.00'), findsOneWidget);
      expect(find.text('Market Cap: \$850.00B'), findsOneWidget);
    });

    testWidgets('should show empty star when not in watchlist', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchResultTile(
              asset: testAsset,
              isInWatchlist: false,
              onToggle: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_border), findsOneWidget);
      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('should show filled star when in watchlist', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchResultTile(
              asset: testAsset,
              isInWatchlist: true,
              onToggle: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('should handle toggle action', (WidgetTester tester) async {
      bool toggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchResultTile(
              asset: testAsset,
              isInWatchlist: false,
              onToggle: () => toggled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.star_border));
      expect(toggled, true);
    });
  });
}