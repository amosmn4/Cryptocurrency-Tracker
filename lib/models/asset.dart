// models/asset.dart
import 'package:flutter/material.dart';
class Asset {
  final String id;
  final String symbol;
  final String name;
  final double currentPrice;
  final double changePercent24h;
  final double marketCap;
  final String image;
  final DateTime lastUpdated;

  Asset({
    required this.id,
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.changePercent24h,
    required this.marketCap,
    required this.image,
    required this.lastUpdated,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] ?? '',
      symbol: json['symbol']?.toString().toUpperCase() ?? '',
      name: json['name'] ?? '',
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      changePercent24h: (json['price_change_percentage_24h'] ?? 0).toDouble(),
      marketCap: (json['market_cap'] ?? 0).toDouble(),
      image: json['image'] ?? '',
      lastUpdated: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
      'current_price': currentPrice,
      'price_change_percentage_24h': changePercent24h,
      'market_cap': marketCap,
      'image': image,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  String get formattedPrice => '\$${currentPrice.toStringAsFixed(2)}';
  String get formattedChange => '${changePercent24h >= 0 ? '+' : ''}${changePercent24h.toStringAsFixed(2)}%';
  Color get changeColor => changePercent24h >= 0 ? Colors.green : Colors.red;
  String get formattedMarketCap => '\$${(marketCap / 1e9).toStringAsFixed(2)}B';
}
