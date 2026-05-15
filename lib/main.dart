import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/rt_auth_repository.dart';
import 'data/repositories/rt_restaurant_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/restaurant_provider.dart';
import 'presentation/providers/ai_provider.dart';
import 'presentation/providers/expense_provider.dart';
import 'presentation/providers/user_history_provider.dart';
import 'presentation/providers/analytics_provider.dart';
import 'presentation/providers/owner_provider.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/home/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final authRepository = RealtimeAuthRepository();
  final restaurantRepository = RealtimeRestaurantRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => AiProvider()),
        ChangeNotifierProvider(create: (_) => UserHistoryProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ExpenseProvider>(
          create: (_) => ExpenseProvider(),
          update: (_, auth, expense) => expense!..setUser(auth.currentUser?.id),
        ),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(
          create: (_) => RestaurantProvider(restaurantRepository)..fetchRestaurants(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, OwnerProvider>(
          create: (_) => OwnerProvider(restaurantRepository),
          update: (_, auth, owner) => owner!..setOwner(auth.currentUser?.id),
        ),
      ],
      child: const FoodyApp(),
    ),
  );
}

class FoodyApp extends StatelessWidget {
  const FoodyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foody Search',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isAuthenticated) {
            return const MainNavigation();
          }
          return const LoginPage();
        },
      ),
    );
  }
}
