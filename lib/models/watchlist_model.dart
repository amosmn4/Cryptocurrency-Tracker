// models/watchlist_model.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'asset.dart';
import '../services/api_service.dart';

class WatchlistModel extends ChangeNotifier {
  List<Asset> _assets = [];
  bool _isLoading = false;
  String _error = '';
  final ApiService _apiService = ApiService();

  List<Asset> get assets => _assets;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> loadWatchlist() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final watchlistIds = prefs.getStringList('watchlist') ?? [];
      
      if (watchlistIds.isNotEmpty) {
        _assets = await _apiService.getAssetsByIds(watchlistIds);
      }
      _error = '';
    } catch (e) {
      _error = 'Failed to load watchlist: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAsset(Asset asset) async {
    if (!_assets.any((a) => a.id == asset.id)) {
      _assets.add(asset);
      await _saveWatchlist();
      notifyListeners();
    }
  }

  Future<void> removeAsset(String assetId) async {
    _assets.removeWhere((asset) => asset.id == assetId);
    await _saveWatchlist();
    notifyListeners();
  }

  Future<void> refreshPrices() async {
    if (_assets.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final ids = _assets.map((a) => a.id).toList();
      _assets = await _apiService.getAssetsByIds(ids);
      _error = '';
    } catch (e) {
      _error = 'Failed to refresh prices: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearWatchlist() async {
    _assets.clear();
    await _saveWatchlist();
    notifyListeners();
  }

  Future<void> _saveWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = _assets.map((asset) => asset.id).toList();
    await prefs.setStringList('watchlist', ids);
  }

  bool isInWatchlist(String assetId) {
    return _assets.any((asset) => asset.id == assetId);
  }
}