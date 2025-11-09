// Import the CartProvider to place the order and clear the cart
import 'package:ecommerce_app/providers/cart_provider.dart';
// Import the screen to show after a successful order
import 'package:ecommerce_app/screens/order_success_screen.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the Provider package for state management
import 'package:provider/provider.dart';

// An enumeration to define the available payment methods
enum PaymentMethod { card, gcash, bank }

// A StatefulWidget is used because this screen needs to manage
// the selected payment method and the loading state.
class PaymentScreen extends StatefulWidget {
  // The final total amount to be paid, passed from the cart screen
  final double totalAmount;

  // Constructor that requires the totalAmount
  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

// The State class for PaymentScreen
class _PaymentScreenState extends State<PaymentScreen> {
  // --- STATE VARIABLES ---

  // Tracks which payment method is currently selected. Defaults to 'card'.
  PaymentMethod _selectedMethod = PaymentMethod.card;
  // Tracks whether the payment is currently being processed
  bool _isLoading = false;

  // --- LOGIC METHOD ---

  // This function simulates payment processing and places the order
  Future<void> _processPayment() async {
    // 1. Set loading to true to show a spinner and disable the button
    setState(() {
      _isLoading = true;
    });

    try {
      // 2. Simulate a network delay (e.g., for a payment gateway)
      await Future.delayed(const Duration(seconds: 3));

      // 3. Check if the widget is still on screen before proceeding
      if (!mounted) return;
      // Get an instance of the CartProvider (listen: false is used
      // because we are just calling methods, not listening for changes)
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      // 4. Place the order by creating a new document in Firestore
      await cartProvider.placeOrder();
      // 5. Clear the cart (both locally and in Firestore)
      await cartProvider.clearCart();

      // 6. If successful, navigate to the OrderSuccessScreen
      if (mounted) {
        // Use pushAndRemoveUntil to clear all previous screens (Cart, Home, etc.)
        // so the user can't press "back" to the payment screen.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
              (route) => false, // This predicate removes all routes
        );
      }
    } catch (e) {
      // 7. If an error occurs (e.g., placeOrder throws an exception)
      if (!mounted) return;
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    } finally {
      // 8. 'finally' always runs, whether the try succeeds or fails
      // Stop the loading indicator
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- UI (BUILD METHOD) ---
  @override
  Widget build(BuildContext context) {
    // Format the total amount into a readable currency string
    final String formattedTotal = '₱${widget.totalAmount.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment'),
      ),
      // Use SingleChildScrollView to prevent overflow if the
      // screen is small (e.g., when the keyboard appears, if fields were added)
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          // Make all children stretch to fill the horizontal space
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- TOTAL AMOUNT DISPLAY ---
            Text(
              'Total Amount:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              formattedTotal, // Display the formatted total
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple), // Use theme color
            ),
            const SizedBox(height: 24),
            const Divider(), // A visual separator

            // --- PAYMENT METHOD SELECTION ---
            Text(
              'Select Payment Method:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // --- Radio Button for Card ---
            RadioListTile<PaymentMethod>(
              title: const Text('Credit/Debit Card'),
              secondary: const Icon(Icons.credit_card),
              value: PaymentMethod.card, // The value this button represents
              groupValue: _selectedMethod, // The currently selected value
              onChanged: (PaymentMethod? value) {
                // This callback runs when the button is tapped
                setState(() {
                  _selectedMethod = value!; // Update the state
                });
              },
            ),

            // --- Radio Button for GCash ---
            RadioListTile<PaymentMethod>(
              title: const Text('GCash'),
              secondary:
              const Icon(Icons.phone_android), // Example icon
              value: PaymentMethod.gcash,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),

            // --- Radio Button for Bank Transfer ---
            RadioListTile<PaymentMethod>(
              title: const Text('Bank Transfer'),
              secondary: const Icon(Icons.account_balance),
              value: PaymentMethod.bank,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),

            const SizedBox(height: 32),

            // --- PAY NOW BUTTON ---
            ElevatedButton(
              // Use the global button style
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              // Disable the button when _isLoading is true
              onPressed: _isLoading ? null : _processPayment,
              // Show a spinner or text based on the loading state
              child: _isLoading
                  ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  : Text('Pay Now ($formattedTotal)'),
            ),
          ],
        ),
      ),
    );
  }
}