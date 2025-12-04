import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:proyecto_fractar/ventanas/Home.dart';
import 'Welcome.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (!snapshot.hasData) {
          return const Welcome(); // CORREGIDO: Llama a la clase Welcome
        }
        return const Home(); // CORREGIDO: Llama a la clase Home
      },
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = [
      EmailAuthProvider(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ACCESO FRACTAR',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontFamily: 'serif', color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SignInScreen(
          providers: providers,
          actions: [
            AuthStateChangeAction<SignedIn>((context, state) {
              // Redirige al Home al iniciar sesión con éxito
              Navigator.of(context).pushReplacementNamed('/home');
            }),
          ],
          headerBuilder: (context, constraints, shrinkOffset) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: AspectRatio(
                aspectRatio: 1,
                child: Icon(Icons.school, size: 100, color: Theme.of(context).colorScheme.primary),
              ),
            );
          },
        ),
      ),
    );
  }
}
 