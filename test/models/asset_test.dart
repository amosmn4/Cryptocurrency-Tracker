// test/models/asset_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';

void main() {
  group('Asset Model Tests', () {
    test('should create Asset from JSON correctly', () {
      final json = {
        'id': 'bitcoin',
        'symbol': 'btc',
        'name': 'Bitcoin',
        'current_price': 45000.0,
        'price_change_percentage_24h': 2.5,
        'market_cap': 850000000000.0,
        'image': 'https://example.com/bitcoin.png',
      };

      final asset = Asset.fromJson(json);

      expect(asset.id, 'bitcoin');
      expect(asset.symbol, 'BTC');
      expect(asset.name, 'Bitcoin');
      expect(asset.currentPrice, 45000.0);
      expect(asset.changePercent24h, 2.5);
      expect(asset.marketCap, 850000000000.0);
      expect(asset.image, 'https://example.com/bitcoin.png');
    });

    test('should handle missing JSON fields gracefully', () {
      final json = <String, dynamic>{};
      final asset = Asset.fromJson(json);

      expect(asset.id, '');
      expect(asset.symbol, '');
      expect(asset.name, '');
      expect(asset.currentPrice, 0.0);
      expect(asset.changePercent24h, 0.0);
      expect(asset.marketCap, 0.0);
      expect(asset.image, '');
    });

    test('should format price correctly', () {
      final asset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.123,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      expect(asset.formattedPrice, '\$45000.12');
    });

    test('should format change percentage correctly', () {
      final positiveAsset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      final negativeAsset = Asset(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 3000.0,
        changePercent24h: -1.5,
        marketCap: 350000000000.0,
        image: 'https://example.com/ethereum.png',
        lastUpdated: DateTime.now(),
      );

      expect(positiveAsset.formattedChange, '+2.50%');
      expect(negativeAsset.formattedChange, '-1.50%');
    });

    test('should return correct change color', () {
      final positiveAsset = Asset(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000.0,
        changePercent24h: 2.5,
        marketCap: 850000000000.0,
        image: 'https://example.com/bitcoin.png',
        lastUpdated: DateTime.now(),
      );

      final negativeAsset = Asset(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 3000.0,
        changePercent24h: -1.5,
        marketCap: 350000000000.0,
        image: 'https://example.com/ethereum.png',
        lastUpdated: DateTime.now(),
      );

      expect(positiveAsset.changeColor, Colors.green);
      expect(negativeAsset.changeColor, Colors.red);
    });

    test('should format market cap correctly', () {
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

      expect(asset.formattedMarketCap, '\$850.00B');
    });
  });
}
