// Import Cloud Firestore for Timestamp
import 'package:cloud_firestore/cloud_firestore.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the 'intl' package for date formatting
import 'package:intl/intl.dart';

// OrderCard is a stateless widget, as it just displays data passed to it
class OrderCard extends StatelessWidget {
  // This map will hold all data for a single order (e.g., total, status, etc.)
  final Map<String, dynamic> orderData;

  // Constructor that requires the orderData map
  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    // --- Date Formatting Logic ---

    // Safely get the 'createdAt' timestamp from the order data. It might be null.
    final Timestamp? timestamp = orderData['createdAt'];
    // This string will hold our human-readable date
    final String formattedDate;

    // Check if the timestamp actually exists
    if (timestamp != null) {
      // If it exists, convert the Timestamp to a standard DateTime object
      // Then use DateFormat to format it into a "MM/dd/yyyy - hh:mm a" string
      formattedDate =
          DateFormat('MM/dd/yyyy - hh:mm a').format(timestamp.toDate());
    } else {
      // If the timestamp is null, use a fallback string
      formattedDate = 'Date not available';
    }

    // --- Widget UI ---

    // Use a Card widget for a nice container with a shadow
    return Card(
      // Add space on the left/right (horizontal) and top/bottom (vertical)
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      // Give the card a slight shadow
      elevation: 3,
      // Add padding inside the card
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        // Use a ListTile for a pre-formatted, clean row layout
        child: ListTile(
          // The main text of the list tile
          title: Text(
            // Access the 'totalPrice'. Cast as 'num' to handle both int and double.
            // Then convert to double and format to 2 decimal places.
            'Total: ₱${(orderData['totalPrice'] as num).toDouble().toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),

          // The text below the title
          subtitle: Text(
            // Access 'itemCount' and 'status' from the data
            // Use '\n' to create a new line
            'Items: ${orderData['itemCount']}\n'
                'Status: ${orderData['status']}',
          ),

          // The widget displayed at the end (right side) of the tile
          trailing: Text(
            formattedDate, // Display our formatted date string
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),

          // Allows the subtitle to have two lines without being cut off
          isThreeLine: true,
        ),
      ),
    );
  }
}