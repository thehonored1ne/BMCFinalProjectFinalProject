// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the 'intl' package for date formatting
import 'package:intl/intl.dart';

// A StatefulWidget is used because this screen has methods
// that interact with the database and show dialogs.
class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  // Get an instance of the Firebase Firestore database
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // This function updates an order's status in Firestore
  // and sends a notification to the user.
  Future<void> _updateOrderStatus(
      String orderId, String newStatus, String userId) async {
    try {
      // 1. Update the 'orders' collection
      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus, // Set the new status
      });

      // 2. Create a new notification for the user
      await _firestore.collection('notifications').add({
        'userId': userId, // The user who placed the order
        'title': 'Order Status Updated',
        'body': 'Your order ($orderId) has been updated to "$newStatus".',
        'orderId': orderId,
        'createdAt': FieldValue.serverTimestamp(), // Use server's time
        'isRead': false, // Mark as unread
      });

      // 3. Show a success message
      if (!mounted) return; // Check if the widget is still on screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated!')),
      );
    } catch (e) {
      // 4. Handle any errors
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  // This function shows a pop-up dialog to select a new status
  void _showStatusDialog(String orderId, String currentStatus, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        // A list of all possible order statuses
        const statuses = [
          'Pending',
          'Processing',
          'Shipped',
          'Delivered',
          'Cancelled'
        ];

        // The pop-up dialog widget
        return AlertDialog(
          title: const Text('Update Order Status'),
          // The content of the dialog is a Column
          content: Column(
            // Make the column only as tall as its children
            mainAxisSize: MainAxisSize.min,
            // Create a list of ListTiles from the 'statuses' list
            children: statuses.map((status) {
              return ListTile(
                title: Text(status),
                // Show a checkmark next to the currently active status
                trailing:
                currentStatus == status ? const Icon(Icons.check) : null,
                // When a status is tapped:
                onTap: () {
                  // 1. Call the update function
                  _updateOrderStatus(orderId, status, userId);
                  // 2. Close the dialog
                  Navigator.of(dialogContext).pop();
                },
              );
            }).toList(),
          ),
          // Actions at the bottom of the dialog
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  // The build method describes the UI of the screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
      ),
      // Use a StreamBuilder to get all orders from Firestore in real-time
      body: StreamBuilder<QuerySnapshot>(
        // Define the stream to listen to
        stream: _firestore
            .collection('orders') // Get all documents from 'orders'
            .orderBy('createdAt',
            descending: true) // Sort them, newest first
            .snapshots(), // Get a real-time stream

        // The builder function rebuilds the UI on new stream events
        builder: (context, snapshot) {
          // --- Handle Stream States ---
          // 1. If loading, show a spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. If error, show an error message
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // 3. If no data, show a "no orders" message
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          // --- Display Data ---
          // 4. If we have data, get the list of order documents
          final orders = snapshot.data!.docs;

          // Build a scrolling list of the orders
          return ListView.builder(
            itemCount: orders.length, // Total number of orders
            itemBuilder: (context, index) {
              // Get the specific order document and its data
              final order = orders[index];
              final orderData = order.data() as Map<String, dynamic>;

              // --- Format Data for Display ---
              // Safely format the timestamp
              final Timestamp? timestamp = orderData['createdAt'];
              final String formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yyyy hh:mm a')
                  .format(timestamp.toDate())
                  : 'No date';

              // Get the status, defaulting to 'Unknown'
              final String status = orderData['status'] ?? 'Unknown';

              // Safely get and format the total price
              final double totalPrice =
              (orderData['totalPrice'] ?? 0.0 as num).toDouble();
              final String formattedTotal =
                  '₱${totalPrice.toStringAsFixed(2)}';

              // Get the user ID
              final String userId = orderData['userId'] ?? 'Unknown User';

              // --- Build the ListTile for this Order ---
              return Card(
                margin: const EdgeInsets.all(8.0),
                // Use a ListTile for a clean, pre-formatted row
                child: ListTile(
                  // Show the Order ID in the title
                  title: Text(
                    'Order ID: ${order.id}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12),
                  ),

                  // Show user, total, and date in the subtitle
                  subtitle: Text(
                      'User: $userId\n'
                          'Total: $formattedTotal | Date: $formattedDate'),

                  // Allow the subtitle to have two lines
                  isThreeLine: true,

                  // Show the status as a colored "Chip" on the right
                  trailing: Chip(
                    label: Text(
                      status,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                    // Set the chip's color based on the status
                    backgroundColor: status == 'Pending'
                        ? Colors.orange
                        : status == 'Processing'
                        ? Colors.blue
                        : status == 'Shipped'
                        ? Colors.deepPurple
                        : status == 'Delivered'
                        ? Colors.green
                        : Colors.red,
                  ),

                  // When the admin taps the card, show the status dialog
                  onTap: () {
                    _showStatusDialog(order.id, status, userId);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}