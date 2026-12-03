import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id, name, category, imageUrl, description;
  final double price;
  final int stock;
  final bool active;
  Product({required this.id, required this.name, required this.category,
      required this.price, required this.stock, this.imageUrl = '',
      this.description = '', this.active = true});

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Product(
      id: d.id,
      name: m['name'] ?? '',
      category: m['category'] ?? '',
      description: m['description'] ?? '',
      imageUrl: m['imageUrl'] ?? '',
      price: (m['price'] ?? 0).toDouble(),
      stock: (m['stock'] ?? 0).toInt(),
      active: m['active'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name, 'category': category, 'description': description,
        'imageUrl': imageUrl, 'price': price, 'stock': stock, 'active': active,
      };
}
