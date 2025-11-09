// Import the core Flutter material design widgets
import 'package:flutter/material.dart';
// Import the core Firebase package, the entry point for all Firebase SDKs
import 'package:firebase_core/firebase_core.dart';
// Import the generated Firebase config file (firebase_options.dart)
import 'firebase_options.dart';
// Import the package to control the native splash screen
import 'package:flutter_native_splash/flutter_native_splash.dart';
// Import the AuthWrapper, which handles user login state
import 'package:ecommerce_app/screens/auth_wrapper.dart';
// Import the CartProvider to manage the shopping cart state
import 'package:ecommerce_app/providers/cart_provider.dart';
// Import Provider, the state management package
import 'package:provider/provider.dart';
// Import Google Fonts package for custom typography
import 'package:google_fonts/google_fonts.dart';

// --- CUSTOM COLOR PALETTE ---
// Define the app's color constants for a consistent theme
const Color kRichBlack = Color(0xFF1D1F24);
const Color kBrown = Color(0xFF8B5E3C);
const Color kLightBrown = Color(0xFFD2B48C);
const Color kOffWhite = Color(0xFFF8F4F0);
const Color kPureWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFF9F9F9);
const Color kJetBlack = Color(0xFF1A1A1A);
const Color kDarkGray = Color(0xFF333333);
const Color kBeigeGold = Color(0xFFC0A485);
// --- END OF COLOR PALETTE ---

// The main entry point for the application
void main() async {
  // Ensure that all Flutter framework bindings are initialized
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Tell the native splash screen to stay visible
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase with the platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Run the root widget of the app
  runApp(
    // Use ChangeNotifierProvider to make the CartProvider
    // available to all widgets in the tree
    ChangeNotifierProvider(
      // The `create` function initializes the CartProvider
      create: (context) => CartProvider(),
      // The child widget that will have access to the provider
      child: const MyApp(),
    ),
  );

  // Once the app is running, remove the native splash screen
  FlutterNativeSplash.remove();
}

// MyApp is the root widget of the application
class MyApp extends StatelessWidget {
  // Constructor for the MyApp widget
  const MyApp({super.key});

  // The build method describes the UI of the widget
  @override
  Widget build(BuildContext context) {
    // MaterialApp is the root widget for a Material Design app
    return MaterialApp(
      // Remove the debug banner from the top-right corner
      debugShowCheckedModeBanner: false,
      // The title of the app (used by the OS)
      title: 'eCommerce App',

      // Define the app's global theme
      theme: ThemeData(
        // Set a default font family (though Google Fonts will override this)
        fontFamily: 'Roboto',
        // Define the app's color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: kBeigeGold, // The color to generate the palette from
          brightness: Brightness.light, // Use light mode
          primary: kJetBlack, // Main interactive color (buttons)
          onPrimary: Colors.white, // Text color on top of primary
          secondary: kDarkGray, // Secondary accent color
          surface: kOffWhite, // Background color for cards, etc.
        ),

        // Enable the Material 3 design system
        useMaterial3: true,
        // Set the default background color for all scaffolds
        scaffoldBackgroundColor: kOffWhite,
        // Apply the 'Inter' font to all text styles, fixing the ₱ sign
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
        // Define the global style for all ElevatedButtons
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kJetBlack, // Button background color
            foregroundColor: Colors.white, // Button text/icon color
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        // Define the global style for all text input fields
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[400]!),
          ),
          labelStyle: TextStyle(color: kJetBlack.withAlpha(204)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kJetBlack, width: 2.0),
          ),
        ),
        // Define the global style for all Card widgets
        cardTheme: CardThemeData(
          elevation: 1, // Slight shadow
          color: Colors.white, // Card background color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias, // Clips the card content to the shape
        ),
        // Define the global style for all AppBars
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, // AppBar background
          foregroundColor: kRichBlack, // Icon and text color
          elevation: 0, // No shadow
          centerTitle: true, // Center the title by default
        ),
      ),

      // The home widget: AuthWrapper checks if the user is logged in
      // and shows either the LoginScreen or HomeScreen
      home: const AuthWrapper(),
    );
  }
}