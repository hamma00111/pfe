import 'package:cmandi/presentation/controler/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final authController = Provider.of<AuthController>(context, listen: false);

    // Initialise le contrôleur et vérifie la session en cache
    await authController.initialize();

    // Simulation d'un temps de chargement
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      if (authController.currentUser != null) {
        // Utilisateur déjà connecté, redirection vers l'accueil
        Navigator.of(context).pushReplacementNamed('/menu');
      } else {
        // Aucun utilisateur en cache, redirection vers l'authentification
        Navigator.of(context).pushReplacementNamed('/auth');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Theme.of(context).colorScheme.primary,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FlutterLogo(size: 100),
              const SizedBox(height: 20),
              Text(
                'Mon Application',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 20),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
