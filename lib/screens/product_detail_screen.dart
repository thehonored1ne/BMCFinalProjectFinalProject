// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the CartProvider to add items to the cart
import 'package:ecommerce_app/providers/cart_provider.dart';
// Import the Provider package for state management
import 'package:provider/provider.dart';

// A StatefulWidget is used because this screen manages its own
// internal state (the quantity of the item).
class ProductDetailScreen extends StatefulWidget {
  // --- WIDGET PROPERTIES ---
  // This map holds all the data for the product (name, price, etc.)
  // It's passed in from the previous screen (e.g., HomeScreen).
  final Map<String, dynamic> productData;
  // The unique ID of the product, also passed in.
  final String productId;

  // Constructor to initialize the widget with its required data
  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  // Creates the mutable state for this widget
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

// The State class for ProductDetailScreen
class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // --- STATE VARIABLE ---
  // This is the internal state that this widget manages.
  int _quantity = 1;

  // --- STATE METHODS ---
  // Method to increment the quantity
  void _incrementQuantity() {
    // setState is called to rebuild the UI with the new quantity
    setState(() {
      _quantity++;
    });
  }

  // Method to decrement the quantity
  void _decrementQuantity() {
    // A guard clause to prevent the quantity from going below 1
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  // The build method describes the UI of the screen
  @override
  Widget build(BuildContext context) {
    // --- DATA EXTRACTION ---
    // Safely extract data from the 'widget.productData' map.
    // Use the '??' (null-coalescing) operator to provide default
    // values in case the data from Firestore is missing.
    final String name = widget.productData['name'] ?? 'Product Name';
    final String description =
        widget.productData['description'] ?? 'No description available.';
    final String imageUrl = widget.productData['imageUrl'] ?? '';

    // Safely get the price.
    // 1. Get 'price' as 'num?' (can be int, double, or null).
    // 2. Use '?.toDouble()' to convert to a double if it's not null.
    // 3. Use '?? 0.0' to default to 0.0 if it was null.
    final double price =
        (widget.productData['price'] as num?)?.toDouble() ?? 0.0;

    // Get an instance of the CartProvider.
    // 'listen: false' is a performance optimization. We are in a build method,
    // but we only need the provider to *call a function* (cart.addItem).
    // We don't need this widget to rebuild if the cart changes.
    final cart = Provider.of<CartProvider>(context, listen: false);

    // --- WIDGET UI ---
    return Scaffold(
      // The AppBar at the top of the screen
      appBar: AppBar(
        // The title is set to the product's name
        title: Text(name),
      ),

      // The body is scrollable, which is important for long descriptions
      // or small screens where the keyboard might appear.
      body: SingleChildScrollView(
        // The main layout Column
        child: Column(
          // Make children like the image and button stretch to fill the width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- PRODUCT IMAGE ---
            // Check if the imageUrl string is not empty
            (imageUrl.isNotEmpty)
            // If we have a URL, attempt to load it from the network
                ? Image.network(
              imageUrl,
              height: 300,
              fit: BoxFit.cover, // Cover the 300px box
              // Show a loading spinner while the image is downloading
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child; // Image is loaded
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              // Show an error icon if the image fails to load
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: Icon(Icons.broken_image, size: 100)),
                );
              },
            )
            // If the imageUrl string *is* empty, show a placeholder
                : const SizedBox(
              height: 300,
              child: Center(child: Icon(Icons.broken_image, size: 100)),
            ),

            // --- PRODUCT INFO ---
            // This Padding contains all the text content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                // Align all text to the left
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Product Price
                  Text(
                    // Format the price to two decimal places
                    '₱${price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.black, // Use theme color
                    ),
                  ),
                  const SizedBox(height: 16),

                  // A visual separator line
                  const Divider(thickness: 1),
                  const SizedBox(height: 16),

                  // "About" Section
                  Text(
                    'About this item',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5, // Increases line spacing for readability
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- QUANTITY STEPPER ---
                  const SizedBox(height: 20),
                  Row(
                    // Center the quantity controls
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Decrement Button
                      IconButton.filledTonal(
                        icon: const Icon(Icons.remove),
                        onPressed: _decrementQuantity, // Calls our state method
                      ),

                      // Quantity Display
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          '$_quantity', // Displays the current state variable
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),

                      // Increment Button
                      IconButton.filled(
                        icon: const Icon(Icons.add),
                        onPressed: _incrementQuantity, // Calls our state method
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- ADD TO CART BUTTON ---
                  ElevatedButton.icon(
                    onPressed: () {
                      // Call the 'addItem' method on the CartProvider
                      cart.addItem(
                        widget.productId,
                        name,
                        price,
                        _quantity, // Pass the current quantity from our state
                      );

                      // Show a confirmation message
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added $_quantity x $name to cart!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Add to Cart'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}