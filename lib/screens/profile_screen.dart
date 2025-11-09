// Import Firebase Authentication for user management (sign out, get user)
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the logger for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// A StatefulWidget is used because this screen manages state (form fields, loading)
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // --- STATE VARIABLES & CONTROLLERS ---

  // Get the Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Get the currently logged-in user (at the time the widget is built)
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  // A GlobalKey for the Form widget, used to validate the form
  final _formKey = GlobalKey<FormState>();
  // Controllers to read and manage text in the password fields
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // A boolean to track the loading state (e.g., when changing password)
  bool _isLoading = false;

  // --- WIDGET LIFECYCLE METHODS ---

  // Dispose is called when the widget is permanently removed from the tree
  @override
  void dispose() {
    // Clean up the text controllers to prevent memory leaks
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- LOGIC METHODS ---

  // This function handles the logic for changing the user's password
  Future<void> _changePassword() async {
    // 1. Validate the form using its GlobalKey
    if (!_formKey.currentState!.validate()) {
      return; // If form is invalid, stop the function
    }

    // 2. Set loading to true to show a spinner on the button
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Call the Firebase Auth method to update the password
      // The '!' (bang operator) asserts that _currentUser is not null
      await _currentUser!.updatePassword(_newPasswordController.text);

      // 4. Show a green success message if successful
      if (!mounted) return; // Check if the widget is still on screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // 5. Clear the form fields after success
      _formKey.currentState!.reset();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

    } on FirebaseAuthException catch (e) {
      // 6. Handle specific Firebase errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to change password: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
      // Log the error code (e.g., 'requires-recent-login') for debugging
      logger.e("Error changing password: ${e.code}");

    } finally {
      // 7. 'finally' block always runs, whether successful or not
      // Stop the loading indicator
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // This function handles the user sign-out logic
  Future<void> _signOut() async {
    try {
      // Get a reference to the Navigator *before* the async call
      // This is a best practice to avoid using 'context' across async gaps
      final navigator = Navigator.of(context);

      // 1. Tell Firebase to sign the user out.
      //    The AuthWrapper's stream will detect this change.
      await _auth.signOut();

      // 2. Pop all screens (ProfileScreen, HomeScreen, etc.)
      //    until we get back to the first screen (the AuthWrapper).
      //    The AuthWrapper will then show the LoginScreen.
      navigator.popUntil((route) => route.isFirst);

    } catch (e) {
      // Handle any errors that might occur during sign-out
      logger.e("Error signing out: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logging out: ${e.toString()}')),
        );
      }
    }
  }

  // --- UI (BUILD METHOD) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The top bar of the screen
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      // A SingleChildScrollView allows the content to scroll
      // if it's too tall, especially when the keyboard appears.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        // The main layout Column for the page
        child: Column(
          // Make all children stretch to fill the width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- User Info Section ---
            Text(
              'Logged in as:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              // Display the user's email, or 'Not logged in' if null
              _currentUser?.email ?? 'Not logged in',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Divider(), // A visual separator
            const SizedBox(height: 16),

            // --- Change Password Section ---
            Text(
              'Change Password',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            // The Form widget that holds the password fields
            Form(
              key: _formKey, // Attach the GlobalKey
              child: Column(
                children: [
                  // --- New Password Field ---
                  TextFormField(
                    controller: _newPasswordController,
                    obscureText: true, // Hides the text
                    decoration:
                    const InputDecoration(labelText: 'New Password'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null; // Return null if valid
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Confirm Password Field ---
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration:
                    const InputDecoration(labelText: 'Confirm Password'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      // Check if this field matches the new password field
                      if (value != _newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null; // Return null if valid
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- "Change Password" Button ---
            ElevatedButton(
              // Use the global theme style
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              // Disable the button if _isLoading is true
              onPressed: _isLoading ? null : _changePassword,
              // Show a spinner or text based on _isLoading
              child: _isLoading
                  ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  : const Text('Change Password'),
            ),

            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),

            // --- "Logout" Button ---
            ElevatedButton(
              // Style this button to be red to indicate a destructive action
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
              ),
              onPressed: _signOut, // Call the sign-out function
              child: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}