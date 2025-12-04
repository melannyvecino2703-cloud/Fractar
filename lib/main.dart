import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'firebase_options.dart';
import 'ventanas/Home.dart';
import 'ventanas/Login.dart';
import 'ventanas/Welcome.dart';

// 1. DEFINICIÓN GLOBAL DE PROVEEDORES DE AUTENTICACIÓN
final providers = [
  // SOLO se deja el proveedor de Correo Electrónico/Contraseña
  EmailAuthProvider(),
  // GoogleProvider ha sido eliminado
];

void main() async{
  // Asegura que los bindings de Flutter estén listos antes de inicializar Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Estilos de fuente solicitados
    const titleStyle = TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold);
    const bodyStyle = TextStyle(fontFamily: 'sans-serif');

    return MaterialApp(
      title: 'Inventario FRACTAR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Colores de tu snippet: Azul Profundo (Primario) y Naranja Vibrante (Secundario)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
          secondary: const Color(0xFFF57C00),
        ),
        useMaterial3: true,
        // Aplicando las fuentes a los temas
        textTheme: TextTheme(
          displayLarge: titleStyle.copyWith(fontSize: 48, color: const Color(0xFF0D47A1)), // Usa el estilo base
          headlineMedium: titleStyle.copyWith(fontSize: 22, color: const Color(0xFF0D47A1)), // Usa el estilo base
          titleLarge: bodyStyle.copyWith(fontSize: 18, fontWeight: FontWeight.bold), // Usa el estilo base
          bodyMedium: bodyStyle.copyWith(fontSize: 14), // Usa el estilo base
        ),
      ),
      // Usamos la ruta inicial '/' para que AuthGate decida dónde ir.
      initialRoute: '/',
      routes: {
        // La ruta principal, que contiene la lógica de autenticación
        '/': (context) => const AuthGate(),
        // Rutas nombradas para navegación simple
        '/welcome': (context) => const Welcome(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const Home(),
        // Las rutas para 'detail' y 'form' no se definen aquí porque
        // se navega a ellas con argumentos usando MaterialPageRoute.
      },
    );
  }
}