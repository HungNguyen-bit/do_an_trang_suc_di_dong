import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// Services
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/firestore_service.dart';

// Screens
import 'screens/admin/admin_dashboard.dart';
import 'screens/customer/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/order_status_screen.dart';
import 'screens/admin/product_list_screen.dart';
import 'screens/admin/order_management_screen.dart';
import 'screens/admin/analytics_screen.dart';
// ...existing code...

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("FATAL ERROR: Failed to initialize Firebase: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        ChangeNotifierProvider(
          create: (_) => CartService(),
        ),
        Provider<FirestoreService>( 
          create: (_) => FirestoreService(),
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
      title: 'LLH Jewelry',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF7F7F7), 
        brightness: Brightness.light, 
        primarySwatch: Colors.pink, 
        primaryColor: const Color(0xFFC7927C),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF212121),
          elevation: 1,
          titleTextStyle: TextStyle(
            color: Color(0xFF212121),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC7927C),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/customer_home': (context) => const HomeScreen(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/cart': (context) => const CartScreen(), 
        '/checkout': (context) => const CheckoutScreen(),
        '/orders': (context) => const OrderStatusScreen(),
        
  '/admin/orders': (context) => const OrderManagementScreen(), 
        '/admin/products': (context) => const ProductListScreen(),
        '/admin/analytics': (context) => const AnalyticsScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<User?>(
      stream: authService.user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        } else {
          return FutureBuilder<String>(
            future: authService.getUserRole(), 
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              
              final role = roleSnapshot.data ?? 'customer'; 

              if (role == 'admin') {
                return const AdminDashboard();
              } else {
                return const HomeScreen();
              }
            },
          );
        }
      },
    );
  }
}