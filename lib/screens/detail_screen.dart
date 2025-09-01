// screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../models/watchlist_model.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  Asset? _detailedAsset;
  bool _isLoading = true;
  String _error = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Asset asset = ModalRoute.of(context)!.settings.arguments as Asset;
    _loadAssetDetails(asset.id);
  }

  Future<void> _loadAssetDetails(String assetId) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final asset = await _apiService.getAssetDetails(assetId);
      setState(() {
        _detailedAsset = asset;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Asset initialAsset = ModalRoute.of(context)!.settings.arguments as Asset;
    final asset = _detailedAsset ?? initialAsset;

    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        actions: [
          Consumer<WatchlistModel>(
            builder: (context, model, child) {
              final isInWatchlist = model.isInWatchlist(asset.id);
              return IconButton(
                icon: Icon(
                  isInWatchlist ? Icons.star : Icons.star_border,
                  color: isInWatchlist ? Colors.orange : Colors.white,
                ),
                onPressed: () {
                  if (isInWatchlist) {
                    model.removeAsset(asset.id);
                  } else {
                    model.addAsset(asset);
                  }
                },
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error),
                      ElevatedButton(
                        onPressed: () => _loadAssetDetails(asset.id),
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header section
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundImage: NetworkImage(asset.image),
                                backgroundColor: Colors.grey.shade200,
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      asset.name,
                                      style: Theme.of(context).textTheme.headlineSmall,
                                    ),
                                    Text(
                                      asset.symbol,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Price section
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Price',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: 8),
                              Text(
                                asset.formattedPrice,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: asset.changeColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  asset.formattedChange,
                                  style: TextStyle(
                                    color: asset.changeColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Market data section
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Market Data',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: 16),
                              _buildDataRow('Market Cap', asset.formattedMarketCap),
                              _buildDataRow('24h Change', asset.formattedChange),
                              _buildDataRow('Last Updated', _formatDateTime(asset.lastUpdated)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}