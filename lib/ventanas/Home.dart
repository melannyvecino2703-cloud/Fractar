import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Importaciones de servicios y modelos
import '../firestore_service.dart';
import '../Product.dart'; // Importación correcta
import 'FormCl.dart';
import 'ProductDetail.dart';

const int stockBajo = 10;

// CLASE CORREGIDA: Ahora se llama Home
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;

    // 1. El StreamBuilder envuelve la mayor parte de la pantalla (body)
    return StreamBuilder<List<Product>>(
      // LÍNEA CORREGIDA: Debe ser getProducts() (plural)
      stream: firestoreService.getProducts(),
      builder: (context, snapshot) {
        // Manejo de estados de conexión
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Muestra el Scaffold con un indicador de carga central
          return Scaffold(
            appBar: _buildAppBar(context, theme),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: _buildAppBar(context, theme),
            body: Center(
                child: Text('Error al cargar: ${snapshot.error}',
                    style: theme.textTheme.bodyLarge)),
          );
        }

        final products = snapshot.data ?? [];

        // 2. Cálculo de Métricas (Lógica DINÁMICA)
        final int totalSKUs = products.length;
        final int lowStockCount =
            products.where((p) => p.stock < stockBajo).length;

        return Scaffold(
          appBar: _buildAppBar(context, theme),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Bienvenido, ${user?.displayName ?? 'Usuario'}!',
                  style: theme.textTheme.titleLarge!
                      .copyWith(color: theme.colorScheme.primary),
                ),
              ),

              // Dashboard Cards con valores dinámicos
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Tarjeta 1: Total SKUs (Total de productos únicos)
                    _buildSummaryCard(context, 'Total SKUs',
                        totalSKUs.toString(), Icons.category, Colors.teal),
                    // Tarjeta 2: Bajo Stock (Cantidad de productos bajo el umbral)
                    _buildSummaryCard(
                        context,
                        'Bajo Stock',
                        lowStockCount.toString(),
                        Icons.warning,
                        lowStockCount > 0 ? Colors.redAccent : Colors.green),
                  ],
                ),
              ),

              // Listado de Productos
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Catálogo de Productos y Servicios',
                  style: theme.textTheme.titleLarge!
                      .copyWith(color: theme.colorScheme.primary),
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Text(
                          'No hay productos en inventario.',
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return _buildProductListTile(context, product);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper para construir el AppBar (extraído para evitar duplicación en StreamBuilder)
  AppBar _buildAppBar(BuildContext context, ThemeData theme) {
    return AppBar(
      title: Text(
        'INVENTARIO FRACTAR',
        style: theme.textTheme.headlineMedium!
            .copyWith(fontFamily: 'serif', color: Colors.white),
      ),
      backgroundColor: theme.colorScheme.primary,
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () => FirebaseAuth.instance.signOut(),
          tooltip: 'Cerrar Sesión',
        ),
        IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.white, size: 30),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormCl()),
          ),
          tooltip: 'Añadir Producto',
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 30),
                  Text(
                    value,
                    style: theme.textTheme.headlineLarge!
                        .copyWith(color: color, fontFamily: 'serif'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.textTheme.bodyMedium!.copyWith(
                    fontFamily: 'sans-serif', fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductListTile(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: product.stock < stockBajo
              ? Colors.red.shade100
              : Colors.green.shade100,
          child: Text(
            '${product.stock}',
            style: theme.textTheme.titleLarge!.copyWith(
              color: product.stock < stockBajo ? Colors.red : Colors.green,
            ),
          ),
        ),
        title: Text(
          product.name,
          style: theme.textTheme.titleLarge!.copyWith(
            color: theme.colorScheme.primary,
            fontFamily: 'sans-serif',
          ),
        ),
        subtitle: Text(
          'Categoría: ${product.category} | Precio: \$${product.price.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium!.copyWith(fontFamily: 'sans-serif'),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetail(product: product),
            ),
          );
        },
      ),
    );
  }
}
