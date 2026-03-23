import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:project/Screens/Checkout/AccountScreen/addrassProvider.dart';
import 'package:project/Screens/Checkout/AccountScreen/profileProvider.dart';
import 'package:project/Screens/Checkout/AccountScreen/themeprovider.dart';
import 'package:project/Screens/Checkout/AccountScreen/wishlistprovider.dart';
import 'package:project/Screens/Checkout/fcmProvider.dart';
import 'package:project/Screens/Checkout/orderProviderScreen.dart';
import 'package:project/utils/colors.dart';
import 'package:project/view/BottomNavigation/BottomNavigationBar.dart';
import 'package:project/view/Cart/cartProvider.dart';
import 'package:project/view/LoginScreen/LoginScreen.dart';
import 'package:project/providers/order_tracking_provider.dart';
import 'package:project/providers/product_review_provider.dart';
import 'package:project/providers/search_provider.dart';
import 'package:project/providers/category_provider.dart';
import 'package:project/providers/user_analytics_provider.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'view/LoginScreen/authProvider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final addressProvider = AddressProvider();
  await addressProvider.loadAddress();

  final profileProvider = ProfileProvider();
  await profileProvider.loadProfile();

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  final fcmProvider = FCMProvider();
  await fcmProvider.initializeFCM();

  runApp(MyApp(
    addressProvider: addressProvider,
    profileProvider: profileProvider,
    themeProvider: themeProvider,
    fcmProvider: fcmProvider,
  ));
}

class MyApp extends StatelessWidget {
  final AddressProvider addressProvider;
  final ProfileProvider profileProvider;
  final ThemeProvider themeProvider;
  final FCMProvider fcmProvider;

  const MyApp({
    super.key,
    required this.addressProvider,
    required this.profileProvider,
    required this.themeProvider,
    required this.fcmProvider,
  });

  @override
  Widget build(BuildContext context) {

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: addressProvider),
        ChangeNotifierProvider.value(value: profileProvider),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: fcmProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderTrackingProvider()),
        ChangeNotifierProvider(create: (_) => ProductReviewProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => UserAnalyticsProvider()..initialize()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: AppColors.white,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.white,
                titleTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
                iconTheme: IconThemeData(color: Colors.black),
              ),
              iconTheme: const IconThemeData(color: Colors.black),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                primary: AppColors.primary,
                onPrimary: Colors.white,
                secondary: AppColors.black,
                onSecondary: Colors.white,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                labelStyle: const TextStyle(color: Colors.black54),
                prefixIconColor: Colors.black,
                suffixIconColor: Colors.black,
              ),
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)], 
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart, size: 100, color: AppColors.primary),
              SizedBox(height: 20),
              Text(
                "Homssey",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.user != null) {
      return const BottomNavigationFrame();
    } else {
      return const LoginScreen();
    }
  }
}
