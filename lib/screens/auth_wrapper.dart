// Import the HomeScreen (shown when logged in)
import 'package:ecommerce_app/screens/home_screen.dart';
// Import the LoginScreen (shown when logged out)
import 'package:ecommerce_app/screens/login_screen.dart';
// Import Firebase Authentication to get the auth stream
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';

// This is the "gatekeeper" widget for your app.
// It listens to the user's authentication state and decides
// which screen to show: LoginScreen or HomeScreen.
class AuthWrapper extends StatelessWidget {
  // Standard constructor for the stateless widget
  const AuthWrapper({super.key});

  @override
  // The build method describes the UI
  Widget build(BuildContext context) {
    // A StreamBuilder listens to a stream and rebuilds the UI
    // whenever new data comes in.
    return StreamBuilder<User?>(
      // This is the core of Firebase Auth: a stream that
      // emits a 'User' object when the user logs in, and
      // 'null' when the user logs out.
      stream: FirebaseAuth.instance.authStateChanges(),

      // The 'builder' function is called every time the stream emits new data
      builder: (context, snapshot) {
        // --- Handle Stream States ---

        // 1. If the connection is still 'waiting' (checking auth state)
        //    show a loading spinner so the user doesn't see a flicker.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. If the snapshot 'hasData' (meaning the 'User' object is not null)
        //    the user is logged in.
        if (snapshot.hasData) {
          // Show the HomeScreen
          return const HomeScreen();
        }

        // 3. If the snapshot 'hasData' is false (meaning the stream
        //    emitted 'null'), the user is logged out.
        // Show the LoginScreen
        return const LoginScreen();
      },
    );
  }
}