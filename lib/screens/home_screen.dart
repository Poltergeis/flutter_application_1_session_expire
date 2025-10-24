import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Provider.of<AuthProvider>(context, listen: false).registerInteraction();
      },
      onPanDown: (_) {
        Provider.of<AuthProvider>(context, listen: false).registerInteraction();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
          actions: [
            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                final seconds = authProvider.secondsRemaining;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Center(
                    child: Text(
                      'Timer: ${seconds}s',
                      style: TextStyle(
                        color: seconds <= 3 ? Colors.red : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
            TextButton(
              onPressed: () {
                Provider.of<AuthProvider>(context, listen: false).logout();
              },
              child: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Pantalla Home',
                style: TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 20),
              Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  final seconds = authProvider.secondsRemaining;
                  return Text(
                    'Cierre automático en: $seconds segundos',
                    style: TextStyle(
                      fontSize: 18,
                      color: seconds <= 3 ? Colors.red : Colors.black87,
                      fontWeight: seconds <= 3 ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              const Text(
                '(Toca la pantalla para reiniciar)',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  Provider.of<AuthProvider>(context, listen: false)
                      .registerInteraction();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
                child: const Text('Ir a Perfil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}