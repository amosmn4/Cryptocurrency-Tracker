// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/watchlist_model.dart';
import '../models/asset.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Watchlist'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              Provider.of<WatchlistModel>(context, listen: false).refreshPrices();
            },
          ),
        ],
      ),
      body: Consumer<WatchlistModel>(
        builder: (context, model, child) {
          if (model.isLoading && model.assets.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }

          if (model.assets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No assets in watchlist',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  SizedBox(height: 8),
                  Text('Tap the search tab to add some assets'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: model.refreshPrices,
            child: Column(
              children: [
                if (model.error.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    color: Colors.red.shade100,
                    child: Text(
                      model.error,
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: model.assets.length,
                    itemBuilder: (context, index) {
                      final asset = model.assets[index];
                      return AssetListTile(
                        asset: asset,
                        onTap: () => _navigateToDetail(asset),
                        onRemove: () => model.removeAsset(asset.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _navigateToDetail(Asset asset) {
    Navigator.pushNamed(
      context,
      '/detail',
      arguments: asset,
    );
  }
}

class AssetListTile extends StatelessWidget {
  final Asset asset;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const AssetListTile({
    Key? key,
    required this.asset,
    required this.onTap,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(asset.image),
          backgroundColor: Colors.grey.shade200,
        ),
        title: Text(
          asset.name,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(asset.symbol),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              asset.formattedPrice,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              asset.formattedChange,
              style: TextStyle(
                color: asset.changeColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        onTap: onTap,
        onLongPress: () => _showRemoveDialog(context),
      ),
    );
  }

  void _showRemoveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${asset.name}'),
        content: Text('Remove this asset from your watchlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              onRemove();
              Navigator.pop(context);
            },
            child: Text('Remove'),
          ),
        ],
      ),
    );
  }
}

