import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../models/watchlist_model.dart';
import '../services/api_service.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  List<Asset> _searchResults = [];
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadPopularAssets();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPopularAssets() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final assets = await _apiService.searchAssets('');
      setState(() {
        _searchResults = assets;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      _loadPopularAssets();
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final assets = await _apiService.searchAssets(query);
      setState(() {
        _searchResults = assets;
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Assets'),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search cryptocurrencies...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: _performSearch,
            ),
          ),
          if (_error.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              color: Colors.red.shade100,
              child: Text(
                _error,
                style: TextStyle(color: Colors.red.shade800),
              ),
            ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final asset = _searchResults[index];
                      return Consumer<WatchlistModel>(
                        builder: (context, model, child) {
                          final isInWatchlist = model.isInWatchlist(asset.id);
                          return SearchResultTile(
                            asset: asset,
                            isInWatchlist: isInWatchlist,
                            onToggle: () {
                              if (isInWatchlist) {
                                model.removeAsset(asset.id);
                              } else {
                                model.addAsset(asset);
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class SearchResultTile extends StatelessWidget {
  final Asset asset;
  final bool isInWatchlist;
  final VoidCallback onToggle;

  const SearchResultTile({
    Key? key,
    required this.asset,
    required this.isInWatchlist,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage:
              asset.image.isNotEmpty ? NetworkImage(asset.image) : null,
          backgroundColor: Colors.grey.shade200,
          child: asset.image.isEmpty
              ? Icon(Icons.currency_bitcoin, color: Colors.grey.shade600)
              : null,
        ),
        title: Text(
          asset.name,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(asset.symbol),
            Text('Market Cap: ${asset.formattedMarketCap}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  asset.formattedPrice,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
              ],
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: onToggle,
              child: Container(
                padding: EdgeInsets.all(8),
                child: Icon(
                  isInWatchlist ? Icons.star : Icons.star_border,
                  color: isInWatchlist ? Colors.orange : Colors.grey,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
