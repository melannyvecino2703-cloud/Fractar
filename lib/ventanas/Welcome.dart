import 'package:flutter/material.dart';

// CLASE CORREGIDA: Ahora se llama Welcome
class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.primary, // Fondo Azul Profundo
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // LOGO y Nombre de la Aplicación
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withOpacity(0.9), // Naranja vibrante
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.palette_sharp, 
                      size: 80, 
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'FRACTAR',
                      style: theme.textTheme.displayLarge!.copyWith(
                        color: Colors.white,
                        fontFamily: 'serif', 
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3.0,
                      ),
                    ),
                    Text(
                      'Imaginar Creando',
                      style: theme.textTheme.headlineMedium!.copyWith(
                        color: Colors.white70,
                        fontFamily: 'sans-serif',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),

              // Botón de Inicio
              ElevatedButton(
                onPressed: () {
                  // Navega a la pantalla de Login
                  Navigator.pushNamed(context, '/login'); 
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'INICIAR GESTIÓN',
                  style: theme.textTheme.titleLarge!.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}