// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/items_service.dart';
import 'services/medicines_service.dart';
import 'services/categories_service.dart';
import 'services/locations_service.dart';
import 'services/notification_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => apiService),
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(apiService),
        ),
        ChangeNotifierProvider<ItemsService>(
          create: (_) => ItemsService(apiService),
        ),
        ChangeNotifierProvider<MedicinesService>(
          create: (_) => MedicinesService(apiService),
        ),
        ChangeNotifierProvider<CategoriesService>(
          create: (_) => CategoriesService(apiService, 'categories'),
        ),
        ChangeNotifierProvider<MedicineCategoriesProvider>(
          create: (_) => MedicineCategoriesProvider(apiService),
        ),
        ChangeNotifierProvider<LocationsService>(
          create: (_) => LocationsService(apiService),
        ),
      ],
      child: MaterialApp(
        title: 'Inventario Personal',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'PE'), Locale('en', 'US')],
        locale: const Locale('es', 'PE'),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),

          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system,
        home: const AppEntry(),
      ),
    );
  }
}

// Provider wrapper para categorías de medicinas
class MedicineCategoriesProvider extends CategoriesService {
  MedicineCategoriesProvider(ApiService apiService)
    : super(apiService, 'medicine-categories');
}

// ── Punto de entrada: Splash → Auth ──
class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onFinished: () {
          setState(() {
            _showSplash = false;
          });
        },
      );
    }
    return const AuthWrapper();
  }
}

// ── Verificar sesión ──
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.checkSavedSession();

    if (authService.isAuthenticated) {
      await NotificationService().requestPermission();
    }

    setState(() {
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Consumer<AuthService>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
