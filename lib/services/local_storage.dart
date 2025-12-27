import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/inventory_item.dart';

/// Helper class for local persistence using SharedPreferences
class LocalStorage {
  static const String _inventoryKey = 'inventory_items';
  static const String _favoritesKey = 'favorite_recipes';
  static const String _historyKey = 'cooking_history';

  // ===================== INVENTORY =====================

  static Future<void> saveInventory(List<InventoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = items.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_inventoryKey, encoded);
  }

  static Future<List<InventoryItem>> loadInventory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_inventoryKey) ?? [];
    return stored
        .map((s) =>
        InventoryItem.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  // ===================== FAVORITES =====================

  static Future<void> saveFavorites(List<Map<String, dynamic>> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = recipes.map((r) => jsonEncode(r)).toList();
    await prefs.setStringList(_favoritesKey, encoded);
  }

  static Future<List<Map<String, dynamic>>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_favoritesKey) ?? [];
    return stored.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
  }

  // ===================== HISTORY =====================

  static Future<void> saveHistory(List<Map<String, dynamic>> history) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = history.map((h) => jsonEncode(h)).toList();
    await prefs.setStringList(_historyKey, encoded);
  }

  static Future<List<Map<String, dynamic>>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_historyKey) ?? [];
    return stored.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
  }
}
