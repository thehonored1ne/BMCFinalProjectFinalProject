// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the screen to navigate to when tapped
import 'package:ecommerce_app/screens/notifications_screen.dart';
// Import Firebase Auth to get the current user
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the logger package for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// A stateless widget to display the notification icon
// It will show a badge if there are unread notifications
class NotificationIcon extends StatelessWidget {
  // Standard constructor for the stateless widget
  const NotificationIcon({super.key});

  @override
  // The build method describes the UI
  Widget build(BuildContext context) {
    // Get the currently logged-in user from Firebase Auth
    final User? user = FirebaseAuth.instance.currentUser;

    // If no user is logged in, don't show the icon
    // Return an empty, invisible box
    if (user == null) {
      return const SizedBox(); // This is an empty widget
    }

    // If the user is logged in, use a StreamBuilder to listen for notifications
    return StreamBuilder<QuerySnapshot>(
      // Define the stream we are listening to
      stream: FirebaseFirestore.instance
          .collection('notifications') // Look at the 'notifications' collection
          .where('userId', isEqualTo: user.uid) // Filter for the current user
          .where('isRead', isEqualTo: false) // Only get unread notifications
          .snapshots(), // Listen for real-time changes

      // The builder function rebuilds the UI whenever new data arrives on the stream
      builder: (context, snapshot) {
        // --- Debugging Logs ---
        logger.i(
            'NotificationIcon Stream: hasData=${snapshot.hasData}, docs.length=${snapshot.data?.docs.length ?? 0}, connectionState=${snapshot.connectionState}');
        if (snapshot.hasError) {
          logger.i('NotificationIcon Error: ${snapshot.error}');
        }
        // --- End Debugging ---

        // Check if the snapshot has data AND the list of documents is not empty
        bool hasUnread = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

        // Log the result for debugging
        logger.i('NotificationIcon: hasUnread = $hasUnread');

        // Use a Badge widget to display a small dot
        return Badge(
          // The dot is only visible if 'hasUnread' is true
          isLabelVisible: hasUnread,
          // The child widget that the badge will appear on
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined), // The icon itself
            tooltip: 'Notifications', // Text shown on long-press
            // Action to perform when the icon is tapped
            onPressed: () {
              // Navigate to the NotificationsScreen
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}