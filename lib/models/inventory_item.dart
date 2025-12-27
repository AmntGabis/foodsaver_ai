/// Model representing a food item in inventory
class InventoryItem {
  final String name;
  final DateTime expirationDate;

  InventoryItem({
    required this.name,
    required this.expirationDate,
  });

  /// Returns true if the item expires within 3 days
  bool get isExpiringSoon {
    final now = DateTime.now();
    return expirationDate.difference(now).inDays <= 3;
  }

  /// Convert item to JSON for local storage
  Map<String, dynamic> toJson() => {
    'name': name,
    'expirationDate': expirationDate.toIso8601String(),
  };

  /// Create InventoryItem from JSON
  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      name: json['name'] as String,
      expirationDate: DateTime.parse(json['expirationDate'] as String),
    );
  }
}
