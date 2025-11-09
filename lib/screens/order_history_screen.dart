// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import Firebase Auth to get the current user
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the custom OrderCard widget to display each order
import 'package:ecommerce_app/widgets/order_card.dart';

// A stateless widget because it just displays data based on the current
// user's auth state and a real-time stream.
class OrderHistoryScreen extends StatelessWidget {
  // Standard constructor for the stateless widget
  const OrderHistoryScreen({super.key});

  @override
  // The build method describes the UI
  Widget build(BuildContext context) {
    // Get the currently logged-in user from Firebase Auth
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      // The body of the scaffold:
      // We check if the user is null (logged out)
      body: user == null
      // If logged out, show a simple message
          ? const Center(
        child: Text('Please log in to see your orders.'),
      )
      // If logged in, show a StreamBuilder to get real-time order data
          : StreamBuilder<QuerySnapshot>(
        // Define the stream to listen to
        stream: FirebaseFirestore.instance
            .collection('orders') // Look at the 'orders' collection
        // Filter the orders to only show ones where 'userId'
        // matches the currently logged-in user's ID
            .where('userId', isEqualTo: user.uid)
        // Sort the orders by their creation date,
        // showing the newest ones first
            .orderBy('createdAt', descending: true)
        // snapshots() creates the real-time stream
            .snapshots(),

        // The builder function rebuilds the UI on new stream events
        builder: (context, snapshot) {
          // --- Handle Stream States ---

          // 1. If the stream is still connecting, show a loading spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. If the stream had an error, display the error message
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // 3. If the stream has data, but the data is empty (no orders found)
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('You have not placed any orders yet.'),
            );
          }

          // --- Display Data ---

          // 4. If we have data, get the list of order documents
          final orderDocs = snapshot.data!.docs;

          // Use a ListView.builder to efficiently create a scrolling list
          return ListView.builder(
            // The total number of items in the list
            itemCount: orderDocs.length,
            // The function that builds each item (an OrderCard)
            itemBuilder: (context, index) {
              // Get the data for the specific order at this index
              final orderData =
              orderDocs[index].data() as Map<String, dynamic>;

              // Return our custom OrderCard widget, passing in the order data
              return OrderCard(orderData: orderData);
            },
          );
        },
      ),
    );
  }
}