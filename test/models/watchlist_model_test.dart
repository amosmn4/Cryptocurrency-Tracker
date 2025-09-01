// test/models/watchlist_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptocurrency_tracker/models/watchlist_model.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';
import 'package:cryptocurrency_tracker/services/api_service.dart';

// Generate mock classes
@GenerateMocks([ApiService])
import 'watchlist_model_test.mocks.dart';

void main() {
  group('WatchlistModel Tests', () {
    late WatchlistModel model;
    late MockApiService mockApiService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockApiService = MockApiService();
      model = WatchlistModel();
      // Replace the private _apiService with our mock
      // Note: In a real implementation, you'd inject the ApiService
    });

    test('should start with empty watchlist', () {
      expect(model.assets, isEmpty);
      expect(model.isLoading, false);
      expect(model.error, '');
    });

    test('should add asset to watchlist', () async {
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      await model.addAsset(asset);

      expect(model.assets.length, 1);
      expect(model.assets.first.id, 'bitcoin');
    });

    test('should not add duplicate assets', () async {
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      await model.addAsset(asset);
      await model.addAsset(asset);

      expect(model.assets.length, 1);
    });

    test('should remove asset from watchlist', () async {
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      await model.addAsset(asset);
      expect(model.assets.length, 1);

      await model.removeAsset('bitcoin');
      expect(model.assets.length, 0);
    });

    test('should check if asset is in watchlist', () async {
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      expect(model.isInWatchlist('bitcoin'), false);
      
      await model.addAsset(asset);
      expect(model.isInWatchlist('bitcoin'), true);
    });

    test('should clear all assets from watchlist', () async {
      final asset1 = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      final asset2 = Asset(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 3000.0,
        changePercent24h: -1.5,
        marketCap: 350000000000.0,
        image: 'https://example.com/ethereum.png',
        lastUpdated: DateTime.now(),
      );

      await model.addAsset(asset1);
      await model.addAsset(asset2);
      expect(model.assets.length, 2);

      await model.clearWatchlist();
      expect(model.assets.length, 0);
    });
  });
}
