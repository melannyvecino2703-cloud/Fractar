import 'package:flutter/material.dart';
import '../Product.dart';
import '../firestore_service.dart';

// CLASE CORREGIDA: Ahora se llama FormCl
class FormCl extends StatefulWidget {
  final Product? product; // Null si es para Crear, No-Null si es para Actualizar
  const FormCl({this.product, super.key});

  @override
  State<FormCl> createState() => _FormClState();
}

class _FormClState extends State<FormCl> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  late int _stock;
  late double _price;
  late String _category;

  final List<String> _categories = ['Kits Didácticos', 'Capacitaciones', 'Material Didáctico', 'Servicios Co-diseño'];

  @override
  void initState() {
    super.initState();
    // Inicialización para Actualizar (UPDATE) o valores por defecto para Crear (CREATE)
    _name = widget.product?.name ?? '';
    _description = widget.product?.description ?? '';
    _stock = widget.product?.stock ?? 0;
    _price = widget.product?.price ?? 0.0;
    _category = widget.product?.category ?? _categories.first;
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final productToSave = Product(
        id: widget.product?.id ?? '', 
        name: _name,
        description: _description,
        stock: _stock,
        price: _price,
        category: _category,
      );

      final Future<void> saveFuture;
      final String successMessage;

      if (widget.product == null) {
        // Operación CREATE
        saveFuture = firestoreService.addProduct(productToSave);
        successMessage = 'Producto/Servicio creado con éxito.';
      } else {
        // Operación UPDATE
        saveFuture = firestoreService.updateProduct(productToSave);
        successMessage = 'Producto/Servicio actualizado con éxito.';
      }

      saveFuture.then((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
        Navigator.pop(context, true); // Regresar
      }).catchError((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $error')),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUpdating = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isUpdating ? 'EDITAR PRODUCTO' : 'NUEVO PRODUCTO',
          style: theme.textTheme.headlineMedium!.copyWith(fontFamily: 'serif', color: Colors.white),
        ),
        backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Detalles del Inventario',
                style: theme.textTheme.headlineLarge!.copyWith(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 20),

              _buildTextFormField(
                label: 'Nombre',
                initialValue: _name,
                validator: (value) => value!.isEmpty ? 'El nombre es obligatorio.' : null,
                onSaved: (value) => _name = value!,
                keyboardType: TextInputType.text,
                icon: Icons.article,
              ),

              _buildTextFormField(
                label: 'Descripción (Uso: ${widget.product == null ? 'ArtCC' : 'FRACTAR'})',
                initialValue: _description,
                validator: (value) => value!.isEmpty ? 'La descripción es obligatoria.' : null,
                onSaved: (value) => _description = value!,
                keyboardType: TextInputType.multiline,
                maxLines: 3,
                icon: Icons.description,
              ),
              
              _buildDropdownField(context),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildTextFormField(
                      label: 'Stock (Inventario)',
                      initialValue: _stock.toString(),
                      validator: (value) {
                        if (value!.isEmpty) return 'Stock es obligatorio.';
                        if (int.tryParse(value) == null) return 'Debe ser un número entero.';
                        return null;
                      },
                      onSaved: (value) => _stock = int.parse(value!),
                      keyboardType: TextInputType.number,
                      icon: Icons.qr_code_sharp,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextFormField(
                      label: 'Precio (\$ Cotización)',
                      initialValue: _price.toStringAsFixed(2),
                      validator: (value) {
                        if (value!.isEmpty) return 'El precio es obligatorio.';
                        if (double.tryParse(value) == null) return 'Debe ser un número válido.';
                        return null;
                      },
                      onSaved: (value) => _price = double.parse(value!),
                      keyboardType: TextInputType.number,
                      icon: Icons.paid,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),

              ElevatedButton.icon(
                icon: Icon(isUpdating ? Icons.save : Icons.add_circle),
                label: Text(
                  isUpdating ? 'ACTUALIZAR PRODUCTO' : 'CREAR PRODUCTO',
                  style: theme.textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                onPressed: _saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required String label,
    required String initialValue,
    required String? Function(String?) validator,
    required void Function(String?) onSaved,
    required TextInputType keyboardType,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontFamily: 'sans-serif'),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary, fontFamily: 'sans-serif'),
          prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.secondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.secondary, width: 2.0),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }
  
  Widget _buildDropdownField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: _category,
        decoration: InputDecoration(
          labelText: 'Categoría',
          labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary, fontFamily: 'sans-serif'),
          prefixIcon: Icon(Icons.class_, color: Theme.of(context).colorScheme.secondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        items: _categories.map((String category) {
          return DropdownMenuItem<String>(
            value: category,
            child: Text(category, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontFamily: 'sans-serif')),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _category = newValue!;
          });
        },
        validator: (value) => value == null ? 'Seleccione una categoría.' : null,
        onSaved: (value) => _category = value!,
      ),
    );
  }
}