// test/widgets/asset_list_tile_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';
import 'package:cryptocurrency_tracker/screens/home_screen.dart';

void main() {
  group('AssetListTile Widget Tests', () {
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

    testWidgets('should display asset information correctly', (WidgetTester tester) async {
      bool tapped = false;
      bool removed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssetListTile(
              asset: testAsset,
              onTap: () => tapped = true,
              onRemove: () => removed = true,
            ),
          ),
        ),
      );

      expect(find.text('Bitcoin'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
      expect(find.text('\$45000.00'), findsOneWidget);
      expect(find.text('+2.50%'), findsOneWidget);
    });

    testWidgets('should handle tap events', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssetListTile(
              asset: testAsset,
              onTap: () => tapped = true,
              onRemove: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ListTile));
      expect(tapped, true);
    });

    testWidgets('should show remove dialog on long press', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssetListTile(
              asset: testAsset,
              onTap: () {},
              onRemove: () {},
            ),
          ),
        ),
      );

      await tester.longPress(find.byType(ListTile));
      await tester.pumpAndSettle();

      expect(find.text('Remove Bitcoin'), findsOneWidget);
      expect(find.text('Remove this asset from your watchlist?'), findsOneWidget);
    });

    testWidgets('should display negative change in red', (WidgetTester tester) async {
      final negativeAsset = Asset(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 3000.0,
        changePercent24h: -1.5,
        marketCap: 350000000000.0,
        image: 'https://via.placeholder.com/50',
        lastUpdated: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssetListTile(
              asset: negativeAsset,
              onTap: () {},
              onRemove: () {},
            ),
          ),
        ),
      );

      final changeText = tester.widget<Text>(
        find.text('-1.50%'),
      );
      expect(changeText.style?.color, Colors.red);
    });

    testWidgets('should display positive change in green', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssetListTile(
              asset: testAsset,
              onTap: () {},
              onRemove: () {},
            ),
          ),
        ),
      );

      final changeText = tester.widget<Text>(
        find.text('+2.50%'),
      );
      expect(changeText.style?.color, Colors.green);
    });
  });
}