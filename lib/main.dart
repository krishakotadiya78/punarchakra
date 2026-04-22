import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_app/auth_screens/login_screen.dart';
import 'package:recycle_app/firebase_options.dart';
import 'package:recycle_app/providers/eco_provider.dart';
import 'package:recycle_app/providers/pickup_provider.dart';
import 'package:recycle_app/screens/home_screen.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EcoProvider()),
        ChangeNotifierProvider(create: (_) => PickupProvider()),
      ],
      child: const RecycleManagementApp(),
    ),
  );
}

class RecycleManagementApp extends StatelessWidget {
  const RecycleManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoRecycle',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,

      // 1. Keep your theme settings
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2D6A4F)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),

      // 2. Define the Home screen
      home: const LoginScreen(),

      // 3. DEFINE THE ROUTES TABLE (This fixes your error)
      routes: {
        '/login': (context) => const LoginScreen(),
        // Define these screens as you create their files:
        '/schedule': (context) => const PlaceholderScreen(title: "Schedule Pickup"),
        '/centers': (context) => const PlaceholderScreen(title: "Recycling Centers"),
        '/scan': (context) => const PlaceholderScreen(title: "AI Waste Scanner"),
        '/rewards': (context) => const PlaceholderScreen(title: "Rewards"),
        '/track': (context) => const PlaceholderScreen(title: "Track Pickup"),
        '/history': (context) => const PlaceholderScreen(title: "Activity History"),
        '/profile': (context) => const PlaceholderScreen(title: "User Profile"),
      },
    );
  }
}

// Temporary Placeholder to prevent crashes until you build the actual screens
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: const Color(0xFF2D6A4F), foregroundColor: Colors.white),
      body: Center(child: Text("Coming Soon: $title Screen", style: const TextStyle(fontSize: 18))),
    );
  }
}