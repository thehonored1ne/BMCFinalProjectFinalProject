// Import the HomeScreen to navigate back to
import 'package:ecommerce_app/screens/home_screen.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';

// A stateless widget, as this screen just displays static information
class OrderSuccessScreen extends StatelessWidget {
  // Standard constructor for the stateless widget
  const OrderSuccessScreen({super.key});

  @override
  // The build method describes the UI of the screen
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Placed!'),
        // This prevents a "back" button from appearing,
        // as we don't want the user to go back to the payment screen.
        automaticallyImplyLeading: false,
      ),
      // Center the content both vertically and horizontally
      body: Center(
        child: Padding(
          // Add padding around the content
          padding: const EdgeInsets.all(16.0),
          // The main layout column
          child: Column(
            // Center the children vertically in the column
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- Success Icon ---
              const Icon(
                Icons.check_circle_outline, // A green checkmark icon
                color: Colors.green,
                size: 100, // A large icon
              ),
              const SizedBox(height: 20), // Vertical spacing

              // --- "Thank You" Text ---
              const Text(
                'Thank You!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // --- Confirmation Message ---
              const Text(
                'Your order has been placed successfully.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center, // Center the text if it wraps
              ),
              const SizedBox(height: 30),

              // --- "Continue Shopping" Button ---
              ElevatedButton(
                // Style the button to be tall
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50), // Make it full-width
                ),
                // Define the action when the button is pressed
                onPressed: () {
                  // Navigate to the HomeScreen
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    // This predicate removes all routes from the stack,
                    // so the user starts fresh on the HomeScreen.
                        (Route<dynamic> route) => false,
                  );
                },
                child: const Text('Continue Shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}