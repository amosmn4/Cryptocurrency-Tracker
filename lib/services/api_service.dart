// services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/asset.dart';

class ApiService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';
  
  Future<List<Asset>> searchAssets(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=50&page=1&sparkline=false'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final allAssets = data.map((item) => Asset.fromJson(item)).toList();
        
        if (query.isEmpty) return allAssets.take(20).toList();
        
        return allAssets.where((asset) => 
          asset.name.toLowerCase().contains(query.toLowerCase()) ||
          asset.symbol.toLowerCase().contains(query.toLowerCase())
        ).toList();
      } else {
        throw Exception('Failed to search assets');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Asset>> getAssetsByIds(List<String> ids) async {
    try {
      final idsString = ids.join(',');
      final response = await http.get(
        Uri.parse('$_baseUrl/coins/markets?vs_currency=usd&ids=$idsString&order=market_cap_desc&sparkline=false'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Asset.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch assets');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Asset> getAssetDetails(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/coins/$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Asset(
          id: data['id'],
          symbol: data['symbol'].toString().toUpperCase(),
          name: data['name'],
          currentPrice: data['market_data']['current_price']['usd'].toDouble(),
          changePercent24h: data['market_data']['price_change_percentage_24h'].toDouble(),
          marketCap: data['market_data']['market_cap']['usd'].toDouble(),
          image: data['image']['large'],
          lastUpdated: DateTime.now(),
        );
      } else {
        throw Exception('Failed to fetch asset details');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
