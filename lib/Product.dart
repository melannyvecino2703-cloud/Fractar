import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final int stock;
  final double price;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.stock,
    required this.price,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'stock': stock,
      'price': price,
      'category': category,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': FirebaseAuth.instance.currentUser?.uid,
    };
  }

  // Crear objeto desde DocumentSnapshot (Para Read)
  factory Product.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    
    if (data == null) {
      throw Exception("Documento de producto no válido");
    }

    return Product(
      id: doc.id,
      name: data['name'] ?? 'Producto Desconocido',
      description: data['description'] ?? 'Sin descripción',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] ?? 'Kit',
    );
  }
}