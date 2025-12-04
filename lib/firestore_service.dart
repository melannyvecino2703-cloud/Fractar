import 'package:cloud_firestore/cloud_firestore.dart';
import 'Product.dart';

class FirestoreService {
  // Referencia a la colección principal
  final CollectionReference productsCollection =
      FirebaseFirestore.instance.collection('productos_fractar');

  Stream<List<Product>> getProducts() {
    return productsCollection
        .orderBy('name', descending: false)
        .snapshots() 
        .map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromSnapshot(doc)).toList();
    });
  }

  // (C) - CREATE: Añadir un nuevo producto
  Future<void> addProduct(Product product) async {
    await productsCollection.add(product.toMap());
  }

  // (U) - UPDATE: Actualizar un producto existente
  Future<void> updateProduct(Product product) async {
    await productsCollection.doc(product.id).update(product.toMap());
  }

  // (D) - DELETE: Eliminar un producto
  Future<void> deleteProduct(String id) async {
    await productsCollection.doc(id).delete();
  }
}

final firestoreService = FirestoreService();