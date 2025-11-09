// Import the CartProvider to get cart data and methods
import 'package:ecommerce_app/providers/cart_provider.dart';
// Import the PaymentScreen to navigate to
import 'package:ecommerce_app/screens/payment_screen.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the Provider package for state management
import 'package:provider/provider.dart';

// This widget is stateless, but it will rebuild whenever the
// CartProvider (which it 'watches') notifies of a change.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  // The build method describes the UI
  Widget build(BuildContext context) {
    // Get the CartProvider instance.
    // This 'Provider.of' call (with the default 'listen: true')
    // subscribes this widget to changes in the CartProvider.
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
      ),
      // The body is a Column to stack the list on top of the totals/button
      body: Column(
        children: [
          // --- ITEM LIST SECTION ---
          // Expanded makes the list take up all available vertical space,
          // pushing the totals section to the bottom of the screen.
          Expanded(
            // Check if the cart is empty
            child: cart.items.isEmpty
            // If empty, show a centered message
                ? const Center(child: Text('Your cart is empty.'))
            // If not empty, build the list of items
                : ListView.builder(
              // The number of items in the list
              itemCount: cart.items.length,
              // This function builds each row (ListTile)
              itemBuilder: (context, index) {
                // Get the specific cart item for this row
                final cartItem = cart.items[index];
                // Use a ListTile for a clean, standard layout
                return ListTile(
                  leading: CircleAvatar(
                    // Show the first letter of the item name
                    child: Text(cartItem.name[0]),
                  ),
                  title: Text(cartItem.name), // Show the item name
                  subtitle:
                  Text('Qty: ${cartItem.quantity}'), // Show quantity
                  // The 'trailing' widget is on the far right
                  trailing: Row(
                    // This makes the Row only as wide as its children
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Display the total price for this line item
                      Text(
                          '₱${(cartItem.price * cartItem.quantity).toStringAsFixed(2)}'),
                      // A delete button
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          // Call the provider method to remove the item
                          cart.removeItem(cartItem.id);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // --- TOTALS SECTION ---
          // A Card at the bottom to display the price breakdown
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              // A Column to stack the subtotal, VAT, and total
              child: Column(
                children: [
                  // Subtotal Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal:', style: TextStyle(fontSize: 16)),
                      // Get the subtotal from the provider
                      Text('₱${cart.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // VAT Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('VAT (12%):', style: TextStyle(fontSize: 16)),
                      // Get the calculated VAT from the provider
                      Text('₱${cart.vat.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  // A horizontal line
                  const Divider(height: 20, thickness: 1),
                  // Total Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      // Get the final total from the provider
                      Text(
                        '₱${cart.totalPriceWithVat.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple), // Use theme color
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // --- PAYMENT BUTTON SECTION ---
          // Padding to give the button some space
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              // Style the button to be tall and full-width
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              // If the cart is empty, 'onPressed' is set to null,
              // which automatically disables the button.
              onPressed: cart.items.isEmpty
                  ? null
                  : () {
                // When pressed, navigate to the PaymentScreen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PaymentScreen(
                      // Pass the final total to the payment screen
                      totalAmount: cart.totalPriceWithVat,
                    ),
                  ),
                );
              },
              // The text on the button
              child: const Text('Proceed to Payment'),
            ),
          ),
        ],
      ),
    );
  }
}