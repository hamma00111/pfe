import 'package:cmandi/presentation/pages/Favorites_Screen.dart';
import 'package:cmandi/presentation/pages/Profile_Screen.dart';
import 'package:cmandi/presentation/pages/Store_Screen.dart';
import 'package:cmandi/presentation/pages/home_screen.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cmandi/presentation/controler/navigation_controller.dart';
//import 'package:cmandi/presentation/screens/home_screen.dart';
// Importez vos autres écrans ici

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final darkMode =
        MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Scaffold(
      body: Obx(() => _getScreen(controller.selectedIndex.value)),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          height: 80,
          elevation: 0,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) =>
              controller.selectedIndex.value = index,
          backgroundColor: darkMode ? Colors.black : Colors.white,
          indicatorColor: darkMode
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.1),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
            NavigationDestination(icon: Icon(Icons.store), label: 'Boutique'),
            NavigationDestination(icon: Icon(Icons.favorite), label: 'Favoris'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const StoreScreen(); // Créez cet écran
      case 2:
        return const FavoritesScreen(); // Créez cet écran
      case 3:
        return const ProfileScreen(); // Créez cet écran
      default:
        return const HomeScreen();
    }
  }
}
