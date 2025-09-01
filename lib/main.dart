// main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/asset.dart';
import 'models/watchlist_model.dart';
import 'services/api_service.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/detail_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WatchlistModel(),
      child: MaterialApp(
        title: 'Crypto Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: MainNavigationScreen(),
        routes: {
          '/detail': (context) => DetailScreen(),
        },
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    HomeScreen(),
    SearchScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load saved watchlist on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WatchlistModel>(context, listen: false).loadWatchlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Consumer<WatchlistModel>(
        builder: (context, model, child) {
          return ListView(
            children: [
              ListTile(
                title: Text('Watchlist Items'),
                subtitle: Text('${model.assets.length} assets tracked'),
                leading: Icon(Icons.list),
              ),
              ListTile(
                title: Text('Clear All Data'),
                subtitle: Text('Remove all assets from watchlist'),
                leading: Icon(Icons.clear_all),
                onTap: () => _showClearDialog(context, model),
              ),
              ListTile(
                title: Text('Refresh Interval'),
                subtitle: Text('Update prices every 30 seconds'),
                leading: Icon(Icons.refresh),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearDialog(BuildContext context, WatchlistModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Watchlist'),
        content: Text('Are you sure you want to remove all assets?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              model.clearWatchlist();
              Navigator.pop(context);
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }
}
