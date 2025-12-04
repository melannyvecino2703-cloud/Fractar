import 'package:flutter/material.dart';
import '../Product.dart';
import '../firestore_service.dart';
import 'FormCl.dart';

// CLASE CORREGIDA: Ahora se llama ProductDetail
class ProductDetail extends StatelessWidget {
  final Product product;
  const ProductDetail({required this.product, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'DETALLE DEL PRODUCTO',
          style: theme.textTheme.headlineMedium!.copyWith(fontFamily: 'serif', color: Colors.white),
        ),
        backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Botón para EDITAR (Operación UPDATE)
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // CORREGIDO: Llama a la clase FormCl
                  builder: (context) => FormCl(product: product),
                ),
              );
            },
            tooltip: 'Editar',
          ),
          // Botón para ELIMINAR (Operación DELETE)
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.white),
            onPressed: () => _confirmDelete(context),
            tooltip: 'Eliminar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              product.name,
              style: theme.textTheme.displayLarge!.copyWith(
                color: theme.colorScheme.primary,
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.label, color: theme.colorScheme.secondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  product.category,
                  style: theme.textTheme.titleLarge!.copyWith(
                    color: theme.colorScheme.secondary,
                    fontFamily: 'sans-serif',
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: product.stock < 10 ? Colors.red.shade100 : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    product.stock < 10 ? 'BAJO STOCK' : 'EN STOCK',
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: product.stock < 10 ? Colors.red.shade900 : Colors.green.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            
            Text(
              'Descripción:',
              style: theme.textTheme.titleLarge!.copyWith(
                color: theme.colorScheme.primary,
                fontFamily: 'sans-serif',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: theme.textTheme.bodyLarge!.copyWith(fontFamily: 'sans-serif'),
            ),
            const SizedBox(height: 20),

            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      Icons.inventory_2,
                      'Unidades en Inventario',
                      '${product.stock}',
                      Colors.blueGrey,
                    ),
                    _buildDetailRow(
                      context,
                      Icons.attach_money,
                      'Precio Unitario (Cotización)',
                      '\$${product.price.toStringAsFixed(2)}',
                      Colors.green.shade700,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge!.copyWith(fontFamily: 'sans-serif'),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleLarge!.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirmar Eliminación',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(fontFamily: 'serif'),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar "${product.name}" de forma permanente?',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontFamily: 'sans-serif'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(), 
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                firestoreService.deleteProduct(product.id).then((_) {
                  Navigator.of(context).pop(); // Cierra el diálogo
                  Navigator.of(context).pop(); // Cierra la pantalla de detalle
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Producto eliminado con éxito.')),
                  );
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al eliminar: $error')),
                  );
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}