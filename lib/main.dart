import 'package:cmandi/core/config/supabase_config.dart';
import 'package:cmandi/core/constants/app_constants.dart';
import 'package:cmandi/core/theme/app_theme.dart';
import 'package:cmandi/data/repositories/auth_repository.dart';
import 'package:cmandi/data/repositories/user_repository.dart';
import 'package:cmandi/presentation/controler/auth_controller.dart';
import 'package:cmandi/presentation/controler/user_controller.dart';
import 'package:cmandi/presentation/pages/Profile_Screen.dart';
import 'package:cmandi/presentation/pages/auth_screen.dart';
import 'package:cmandi/presentation/pages/home_screen.dart';
import 'package:cmandi/presentation/pages/navigation_menu.dart';
import 'package:cmandi/presentation/pages/signup_screen.dart';
import 'package:cmandi/presentation/pages/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser Supabase
  await SupabaseConfig.initialize();

  runApp(
    MultiProvider(
      providers: [
        // Fournir le client Supabase (si nécessaire pour d'autres composants)
        Provider<SupabaseClient>(create: (context) => SupabaseConfig.client),

        // Fournir le repository Auth
        Provider<AuthRepository>(create: (context) => AuthRepository()),

        // Fournir le repository User
        Provider<UserRepository>(create: (context) => UserRepository()),

        // Fournir le contrôleur Auth avec AuthRepository (correction ici)
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(context.read<AuthRepository>()),
        ),

        // Fournir le contrôleur User
        ChangeNotifierProvider<UserController>(
          create: (context) => UserController(context.read<UserRepository>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const HomeScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/menu': (context) => const NavigationMenu(),
        '/profile': (context) => const ProfileScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
