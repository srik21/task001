class Product {
  String id; // 5 alphanumeric characters
  String name;
  String description;
  int stock;
  String? imagePath;
  String addedBy;
  String timestamp;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.stock,
    this.imagePath,
    this.addedBy = "AlgoBotix_User", // Hardcoded username [cite: 7]
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'name': name, 'description': description,
      'stock': stock, 'imagePath': imagePath,
      'addedBy': addedBy, 'timestamp': timestamp,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'], name: map['name'], description: map['description'],
      stock: map['stock'], imagePath: map['imagePath'],
      addedBy: map['addedBy'], timestamp: map['timestamp'],
    );
  }
}