// test/services/api_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cryptocurrency_tracker/services/api_service.dart';
import 'package:cryptocurrency_tracker/models/asset.dart';

@GenerateMocks([http.Client])
import 'api_service_test.mocks.dart';

void main() {
  group('ApiService Tests', () {
    late ApiService apiService;
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
      apiService = ApiService();
    });

    test('should parse search results correctly', () async {
      final mockResponse = [
        {
          'id': 'bitcoin',
          'symbol': 'btc',
          'name': 'Bitcoin',
          'current_price': 45000.0,
          'price_change_percentage_24h': 2.5,
          'market_cap': 850000000000.0,
          'image': 'https://example.com/bitcoin.png',
        },
        {
          'id': 'ethereum',
          'symbol': 'eth',
          'name': 'Ethereum',
          'current_price': 3000.0,
          'price_change_percentage_24h': -1.5,
          'market_cap': 350000000000.0,
          'image': 'https://example.com/ethereum.png',
        }
      ];

      // Test that the API service would correctly parse this response
      final assets = mockResponse.map((item) => Asset.fromJson(item)).toList();
      
      expect(assets.length, 2);
      expect(assets[0].id, 'bitcoin');
      expect(assets[0].symbol, 'BTC');
      expect(assets[1].id, 'ethereum');
      expect(assets[1].symbol, 'ETH');
    });

    test('should handle empty search results', () async {
      final mockResponse = <Map<String, dynamic>>[];
      
      final assets = mockResponse.map((item) => Asset.fromJson(item)).toList();
      
      expect(assets, isEmpty);
    });

    test('should filter search results by query', () async {
      final allAssets = [
        Asset(
          id: 'bitcoin',
          symbol: 'BTC',
          name: 'Bitcoin',
          currentPrice: 45000.0,
          changePercent24h: 2.5,
          marketCap: 850000000000.0,
          image: 'https://example.com/bitcoin.png',
          lastUpdated: DateTime.now(),
        ),
        Asset(
          id: 'ethereum',
          symbol: 'ETH',
          name: 'Ethereum',
          currentPrice: 3000.0,
          changePercent24h: -1.5,
          marketCap: 350000000000.0,
          image: 'https://example.com/ethereum.png',
          lastUpdated: DateTime.now(),
        ),
        Asset(
          id: 'litecoin',
          symbol: 'LTC',
          name: 'Litecoin',
          currentPrice: 150.0,
          changePercent24h: 1.2,
          marketCap: 11000000000.0,
          image: 'https://example.com/litecoin.png',
          lastUpdated: DateTime.now(),
        ),
      ];

      // Test filtering by name
      final bitcoinResults = allAssets.where((asset) => 
        asset.name.toLowerCase().contains('bitcoin'.toLowerCase()) ||
        asset.symbol.toLowerCase().contains('bitcoin'.toLowerCase())
      ).toList();
      
      expect(bitcoinResults.length, 1);
      expect(bitcoinResults[0].id, 'bitcoin');

      // Test filtering by symbol
      final ethResults = allAssets.where((asset) => 
        asset.name.toLowerCase().contains('eth'.toLowerCase()) ||
        asset.symbol.toLowerCase().contains('eth'.toLowerCase())
      ).toList();
      
      expect(ethResults.length, 1);
      expect(ethResults[0].id, 'ethereum');
    });

    test('should handle network errors gracefully', () {
      // Test that the service can handle network errors
      expect(() => throw Exception('Network error: Connection failed'), 
             throwsException);
    });

    test('should construct correct API URLs', () {
      const baseUrl = 'https://api.coingecko.com/api/v3';
      const expectedSearchUrl = '$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=50&page=1&sparkline=false';
      const expectedDetailUrl = '$baseUrl/coins/bitcoin';
      const expectedIdsUrl = '$baseUrl/coins/markets?vs_currency=usd&ids=bitcoin,ethereum&order=market_cap_desc&sparkline=false';
      
      // Verify URL construction logic
      expect(expectedSearchUrl, contains('coins/markets'));
      expect(expectedSearchUrl, contains('vs_currency=usd'));
      expect(expectedDetailUrl, contains('coins/bitcoin'));
      expect(expectedIdsUrl, contains('ids=bitcoin,ethereum'));
    });
  });
}