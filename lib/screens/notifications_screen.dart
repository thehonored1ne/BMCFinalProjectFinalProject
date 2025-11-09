// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import Firebase Auth to get the current user
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the 'intl' package for date formatting
import 'package:intl/intl.dart';
// Import the logger for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// A StatefulWidget is used because this screen has logic
// that might change over time (e.g., the user logs out).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // --- STATE VARIABLES & CONTROLLERS ---

  // Get the currently logged-in user *once* when the state is initialized
  final User? _user = FirebaseAuth.instance.currentUser;
  // Get the Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- LOGIC METHODS ---

  // This function marks a single notification as read in Firestore
  Future<void> _markAsRead(String docId) async {
    // If no user, do nothing
    if (_user == null) return;
    try {
      // Find the specific notification by its document ID and update it
      await _firestore
          .collection('notifications')
          .doc(docId)
          .update({'isRead': true});
    } catch (e) {
      // Handle any errors
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark as read: $e')),
      );
    }
  }

  // This function marks ALL unread notifications as read
  Future<void> _markAllAsRead() async {
    if (_user == null) return;

    // 1. Find all notifications for this user that are unread
    final querySnapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: _user.uid)
        .where('isRead', isEqualTo: false)
        .get();

    // If there are no unread messages, do nothing
    if (querySnapshot.docs.isEmpty) {
      return;
    }

    // 2. Use a "batch write" to update all docs in a single request
    // This is much more efficient than updating them one by one.
    final batch = _firestore.batch();
    for (var doc in querySnapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    // 3. Commit (send) the batch request to Firestore
    await batch.commit();
  }

  // --- UI (BUILD METHOD) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        // Add an action button to the app bar
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all), // The "mark all" icon
            tooltip: 'Mark all as read',
            onPressed: _markAllAsRead, // Call our function when pressed
          ),
        ],
      ),
      // If the user is logged out, show a message
      body: _user == null
          ? const Center(child: Text('Please log in.'))
      // If the user is logged in, show the StreamBuilder
          : StreamBuilder<QuerySnapshot>(
        // Define the stream to listen to
        stream: _firestore
            .collection('notifications')
            .where('userId', isEqualTo: _user.uid) // Filter for this user
            .orderBy('createdAt',
            descending: true) // Show newest first
            .snapshots(), // Listen for real-time updates

        // The builder function rebuilds the UI on new stream events
        builder: (context, snapshot) {
          // --- Debugging Logs ---
          logger.i(
              'NotificationsScreen Stream: hasData=${snapshot.hasData}, docs.length=${snapshot.data?.docs.length ?? 0}, connectionState=${snapshot.connectionState}');
          if (snapshot.hasError) {
            logger.i('NotificationsScreen Error: ${snapshot.error}');
          }
          // --- End Debugging ---

          // 1. Handle loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Handle no data or empty list
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            logger.i('NotificationsScreen: No data or empty list');
            return const Center(child: Text('You have no notifications.'));
          }

          // 3. If we have data, get the list of documents
          final docs = snapshot.data!.docs;
          logger.i(
              'NotificationsScreen: Building list with ${docs.length} items');

          // Use a ListView.builder to create a scrolling list
          return ListView.builder(
            itemCount: docs.length, // Total number of items
            itemBuilder: (context, index) {
              // Get the specific document and its data for this row
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              // --- Determine Style based on 'isRead' ---
              // Safely check 'isRead', defaulting to false if null
              final bool isRead = data['isRead'] ?? false;

              // Set the title style (bold or normal)
              final titleStyle = TextStyle(
                fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
              );
              // Set the icon style (color)
              final leadingIcon = Icon(
                Icons.circle,
                color: isRead ? Colors.grey : Colors.deepPurple,
                size: 12,
              );
              // --- End Style ---

              // Format the timestamp into a readable string
              final timestamp = (data['createdAt'] as Timestamp?);
              final formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yy hh:mm a')
                  .format(timestamp.toDate())
                  : '';

              // Return a ListTile for this notification
              return ListTile(
                leading: leadingIcon, // The (grey or purple) dot
                title: Text(
                  data['title'] ?? 'No Title',
                  style: titleStyle,
                ),
                subtitle: Text(
                  '${data['body'] ?? ''}\n$formattedDate',
                ),
                isThreeLine: true, // Allows for 2 lines in the subtitle
                // When the user taps this specific tile...
                onTap: () => _markAsRead(doc.id), // ...mark it as read
              );
            },
          );
        },
      ),
    );
  }
}