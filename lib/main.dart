import 'package:flutter/material.dart';

import 'models/inventory_item.dart';
import 'services/local_storage.dart';
import 'widgets/add_item_dialog.dart';
import 'widgets/edit_item_dialog.dart';

void main() {
  runApp(const FoodSaverApp());
}

/// Root application widget
class FoodSaverApp extends StatelessWidget {
  const FoodSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodSaver AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

/// Splash screen shown on app start
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.restaurant_menu, size: 64),
            SizedBox(height: 12),
            Text('FoodSaver AI', style: TextStyle(fontSize: 22)),
            SizedBox(height: 12),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// Simple login screen (UI only)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (emailController.text.trim().isEmpty ||
                    passController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter email and password'),
                    ),
                  );
                  return;
                }

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recipe model (stored locally for favorites/history)
class Recipe {
  final String title;
  final String body;
  final DateTime createdAt;

  Recipe({
    required this.title,
    required this.body,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

/// History entry model (cooked recipes)
class HistoryEntry {
  final String title;
  final String body;
  final DateTime cookedAt;

  HistoryEntry({
    required this.title,
    required this.body,
    required this.cookedAt,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'cookedAt': cookedAt.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      title: json['title'] as String,
      body: json['body'] as String,
      cookedAt: DateTime.parse(json['cookedAt'] as String),
    );
  }
}

/// Home screen with bottom navigation
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<Recipe> _favorites = [];
  final List<HistoryEntry> _history = [];

  bool _favLoading = true;
  bool _historyLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadHistory();
  }

  Future<void> _loadFavorites() async {
    final raw = await LocalStorage.loadFavorites();
    setState(() {
      _favorites
        ..clear()
        ..addAll(raw.map(Recipe.fromJson));
      _favLoading = false;
    });
  }

  Future<void> _loadHistory() async {
    final raw = await LocalStorage.loadHistory();
    setState(() {
      _history
        ..clear()
        ..addAll(raw.map(HistoryEntry.fromJson));
      _historyLoading = false;
    });
  }

  void _addToFavorites(Recipe r) {
    final exists = _favorites.any((e) => e.title == r.title && e.body == r.body);
    if (exists) return;

    setState(() => _favorites.insert(0, r));
    LocalStorage.saveFavorites(_favorites.map((e) => e.toJson()).toList());
  }

  void _removeFromFavorites(int i) {
    setState(() => _favorites.removeAt(i));
    LocalStorage.saveFavorites(_favorites.map((e) => e.toJson()).toList());
  }

  void _addToHistory(Recipe r) {
    final entry = HistoryEntry(
      title: r.title,
      body: r.body,
      cookedAt: DateTime.now(),
    );
    setState(() => _history.insert(0, entry));
    LocalStorage.saveHistory(_history.map((e) => e.toJson()).toList());
  }

  void _removeHistory(int i) {
    setState(() => _history.removeAt(i));
    LocalStorage.saveHistory(_history.map((e) => e.toJson()).toList());
  }

  void _clearHistory() {
    setState(() => _history.clear());
    LocalStorage.saveHistory([]);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const InventoryScreen(),
      AIRecipeScreen(onSave: _addToFavorites, onCooked: _addToHistory),
      FavoritesScreen(
        favorites: _favorites,
        loading: _favLoading,
        onDelete: _removeFromFavorites,
      ),
      HistoryScreen(
        history: _history,
        loading: _historyLoading,
        onDelete: _removeHistory,
        onClear: _clearHistory,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FoodSaver AI'),
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome),
            label: 'AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}

/// Inventory screen: add/edit/delete + persist (SharedPreferences)
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final List<InventoryItem> _items = [];
  bool _loading = true;

  // Search/filter/sort
  String _query = '';
  bool _onlyExpiringSoon = false;
  bool _sortByDate = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await LocalStorage.loadInventory();
    setState(() {
      _items
        ..clear()
        ..addAll(data);
      _loading = false;
    });
  }

  Future<void> _save() async {
    await LocalStorage.saveInventory(_items);
  }

  List<InventoryItem> get _visibleItems {
    var list = _items.where((item) {
      final q = _query.toLowerCase().trim();
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q);
    }).toList();

    if (_onlyExpiringSoon) {
      list = list.where((i) => i.isExpiringSoon).toList();
    }

    if (_sortByDate) {
      list.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    } else {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return list;
  }

  Future<void> _addItem() async {
    final result = await showDialog<InventoryItem>(
      context: context,
      builder: (_) => const AddItemDialog(),
    );

    if (result != null) {
      setState(() => _items.add(result));
      await _save();
    }
  }

  Future<void> _editItem(int index) async {
    final updated = await showDialog<InventoryItem>(
      context: context,
      builder: (_) => EditItemDialog(initialItem: _items[index]),
    );

    if (updated != null) {
      setState(() => _items[index] = updated);
      await _save();
    }
  }

  Future<void> _deleteItem(int index) async {
    setState(() => _items.removeAt(index));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_items.isEmpty) {
      return Center(
        child: FilledButton.icon(
          onPressed: _addItem,
          icon: const Icon(Icons.add),
          label: const Text('Add first item'),
        ),
      );
    }

    final visible = _visibleItems;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Expiring soon'),
                      selected: _onlyExpiringSoon,
                      onSelected: (v) => setState(() => _onlyExpiringSoon = v),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Sort by date'),
                      selected: _sortByDate,
                      onSelected: (_) => setState(() => _sortByDate = true),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Sort by name'),
                      selected: !_sortByDate,
                      onSelected: (_) => setState(() => _sortByDate = false),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
              itemCount: visible.length,
              itemBuilder: (_, i) {
                final item = visible[i];
                final originalIndex = _items.indexOf(item);
                final dateStr =
                item.expirationDate.toLocal().toString().split(' ')[0];

                return Card(
                  color: item.isExpiringSoon
                      ? Colors.red.withOpacity(0.12)
                      : null,
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text('Expires on: $dateStr'),
                    onTap: () => _editItem(originalIndex),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteItem(originalIndex),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// AI recipe screen (mock generation)
class AIRecipeScreen extends StatefulWidget {
  final void Function(Recipe) onSave;
  final void Function(Recipe) onCooked;

  const AIRecipeScreen({
    super.key,
    required this.onSave,
    required this.onCooked,
  });

  @override
  State<AIRecipeScreen> createState() => _AIRecipeScreenState();
}

class _AIRecipeScreenState extends State<AIRecipeScreen> {
  final controller = TextEditingController();
  Recipe? _recipe;
  bool _loading = false;

  Future<void> _generate() async {
    final prompt = controller.text.trim();
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a prompt')),
      );
      return;
    }

    setState(() {
      _loading = true;
      _recipe = null;
    });

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _loading = false;
      _recipe = Recipe(
        title: _makeTitle(prompt),
        body: _makeBody(prompt),
        createdAt: DateTime.now(),
      );
    });
  }

  String _makeTitle(String prompt) {
    final p = prompt.toLowerCase();
    if (p.contains('protein')) return 'High-Protein Meal';
    if (p.contains('vegetable')) return 'Vegetable Dish';
    if (p.contains('chicken')) return 'Chicken Recipe';
    return 'Recipe Suggestion';
  }

  String _makeBody(String prompt) {
    return '''
Prompt: $prompt

Ingredients:
- Main ingredient from inventory
- Vegetables / sides
- Salt, pepper, olive oil

Steps:
1) Prepare ingredients.
2) Cook main ingredient.
3) Add vegetables and season.
4) Serve warm.

Tip:
Use items that expire soon first.
''';
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Prompt',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loading ? null : _generate,
            icon: _loading
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.auto_awesome),
            label: Text(_loading ? 'Generating...' : 'Generate'),
          ),
          const SizedBox(height: 16),
          if (_recipe != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _recipe!.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(_recipe!.body),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        FilledButton(
                          onPressed: () => widget.onSave(_recipe!),
                          child: const Text('Save to Favorites'),
                        ),
                        FilledButton.tonal(
                          onPressed: () => widget.onCooked(_recipe!),
                          child: const Text('Mark as Cooked'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Favorites screen
class FavoritesScreen extends StatelessWidget {
  final List<Recipe> favorites;
  final bool loading;
  final void Function(int) onDelete;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.loading,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (favorites.isEmpty) return const Center(child: Text('No favorites'));

    return ListView.builder(
      itemCount: favorites.length,
      itemBuilder: (_, i) {
        final r = favorites[i];
        return Card(
          child: ListTile(
            title: Text(r.title),
            subtitle: Text(r.createdAt.toLocal().toString().split('.')[0]),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => onDelete(i),
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(r.title),
                  content: SingleChildScrollView(child: Text(r.body)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// History screen
class HistoryScreen extends StatelessWidget {
  final List<HistoryEntry> history;
  final bool loading;
  final void Function(int) onDelete;
  final VoidCallback onClear;

  const HistoryScreen({
    super.key,
    required this.history,
    required this.loading,
    required this.onDelete,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (history.isEmpty) return const Center(child: Text('No history yet'));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Text(
                'History',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_sweep),
                label: const Text('Clear'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: history.length,
            itemBuilder: (_, i) {
              final h = history[i];
              return Card(
                child: ListTile(
                  title: Text(h.title),
                  subtitle: Text(h.cookedAt.toLocal().toString().split('.')[0]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => onDelete(i),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(h.title),
                        content: SingleChildScrollView(child: Text(h.body)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
