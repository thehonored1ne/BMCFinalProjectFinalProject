// Import the screen to navigate back to
import 'package:ecommerce_app/screens/login_screen.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import Firebase Authentication for creating a user
import 'package:firebase_auth/firebase_auth.dart';
// Import Cloud Firestore to save user data
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the logger for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// This is a StatefulWidget because it needs to manage text,
// loading state, and form validation.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // A GlobalKey for the Form widget to validate input fields
  final _formKey = GlobalKey<FormState>();
  // Controllers to read the text from the email and password fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // A boolean to track loading state (e.g., for showing a spinner)
  bool _isLoading = false;
  // Instances of Firebase services
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Clean up the controllers when the widget is removed from the screen
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // The main function to handle the sign-up logic
  Future<void> _signUp() async {
    // First, check if the form fields (email, password) are valid
    if (!_formKey.currentState!.validate()) {
      return; // If not valid, stop the function
    }

    // Set loading to true to show the progress indicator
    setState(() {
      _isLoading = true;
    });

    try {
      // --- Firebase Authentication ---
      // Attempt to create a new user with email and password
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(), // Use .trim() to remove whitespace
        password: _passwordController.text.trim(),
      );

      // --- Firestore Database ---
      // If the user was successfully created (userCredential.user is not null)
      if (userCredential.user != null) {
        // Create a new document in the 'users' collection
        // The document ID will be the user's unique UID from Firebase Auth
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': _emailController.text.trim(),
          'role': 'user', // Assign a default role
          'createdAt': FieldValue.serverTimestamp(), // Add a creation timestamp
        });
      }
      // Note: Navigation is handled by the AuthWrapper,
      // which is listening to auth state changes.

      if (!mounted) return;
      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Please log in.'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate back to the LoginScreen by replacing this screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );

    } on FirebaseAuthException catch (e) {
      // --- Error Handling ---
      // Handle specific errors from Firebase Auth
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists for that email.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is not valid.';
      }

      // Check if the widget is still on screen before showing a SnackBar
      if (!mounted) return;

      // Show a red SnackBar with the error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      // Handle any other unexpected errors
      logger.e(e); // Log the full error to the console
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An unexpected error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    // Whether it succeeded or failed, stop the loading indicator
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // The build method describes the UI of the screen
  @override
  Widget build(BuildContext context) {
    // Get the screen height for responsive spacing
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      // SafeArea prevents the UI from being hidden by OS elements (status bar, notch)
      body: SafeArea(
        // SingleChildScrollView allows the screen to scroll if the content
        // is too tall (e.g., when the keyboard appears)
        child: SingleChildScrollView(
          child: Padding(
            // Apply horizontal padding to all content
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            // The Form widget that uses our _formKey for validation
            child: Form(
              key: _formKey,
              // The main layout of the form
              child: Column(
                // Make all children stretch to fill the horizontal space
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Logo and Title ---
                  // Use screen height for responsive vertical spacing
                  SizedBox(height: screenHeight * 0.05),

                  // Display the logo image
                  Image.asset(
                    'assets/images/splash_logo.png',
                    height: 200,
                  ),
                  const SizedBox(height: 16),

                  // Main title
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    'Join our exclusive marketplace',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),

                  // --- Email Input Field ---
                  TextFormField(
                    controller: _emailController, // Binds to our controller
                    // Use the custom styling from the helper method
                    decoration: buildInputDecoration(
                      hint: 'Email',
                      icon: Icons.email_outlined,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    // Validation logic
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      // Basic email format validation using a regular expression
                      bool isValid = RegExp(
                          r"^[a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                          .hasMatch(value);
                      if (!isValid) {
                        return 'Please enter a valid email';
                      }
                      return null; // Return null if valid
                    },
                  ),

                  const SizedBox(height: 16),

                  // --- Password Input Field ---
                  TextFormField(
                    controller: _passwordController, // Binds to our controller
                    obscureText: true, // Hides the password text
                    decoration: buildInputDecoration(
                      hint: 'Password',
                      icon: Icons.lock_outline,
                    ),
                    // Validation logic
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null; // Return null if valid
                    },
                  ),

                  const SizedBox(height: 24),

                  // --- Create Account Button ---
                  ElevatedButton(
                    // Use the global button style defined in main.dart
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Disable the button when _isLoading is true
                    onPressed: _isLoading ? null : _signUp,
                    // Show either a loading spinner or the text
                    child: _isLoading
                        ? const CircularProgressIndicator(
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                        : const Text('CREATE ACCOUNT'),
                  ),

                  const SizedBox(height: 20),

                  // --- "Sign In" Navigation ---
                  TextButton(
                    onPressed: () {
                      // Navigate to the LoginScreen, replacing this screen
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    // Style for the button's ripple effect
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[300],
                    ),
                    // Use RichText to style "Sign In" differently
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        // Default style for the text
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        children: [
                          const TextSpan(text: "Already have an account? "),
                          TextSpan(
                            text: 'Sign In',
                            // Bolder, black style for the "Sign In" part
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Add some final padding at the bottom
                  SizedBox(height: screenHeight * 0.05),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper Method ---
  // A reusable method to create a consistent InputDecoration for text fields
  InputDecoration buildInputDecoration(
      {required String hint, required IconData icon}) {
    // Define custom colors for the field
    final fillColor = Color(0xFFF6F6F6);
    final borderColor = Color(0xFFE8E8E8);

    return InputDecoration(
      prefixIcon: Icon(
        icon,
        color: Colors.grey[500],
      ),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[500]),
      // Make the field have a background color
      filled: true,
      fillColor: fillColor,
      // Define the border style when the field is enabled (not focused)
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor, width: 1.0),
      ),
      // Define the border style when the field is focused
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).primaryColor, // Use the theme's primary color
          width: 2.0,
        ),
      ),
      // Define the border style when there is a validation error
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.red,
          width: 2.0,
        ),
      ),
      // Define the border style when focused and in an error state
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.red,
          width: 2.0,
        ),
      ),
    );
  }
}