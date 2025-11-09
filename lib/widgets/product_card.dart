// Import the core Flutter material design widgets
import 'package:flutter/material.dart';
// Import the Provider package for state management
import 'package:provider/provider.dart';
// Import the CartProvider to access the app's shared cart state
import 'package:ecommerce_app/providers/cart_provider.dart';

// A StatefulWidget is used because this card manages its own internal state (the quantity)
class ProductCard extends StatefulWidget {
  // --- Widget Properties ---
  // These are the values passed *into* the widget from its parent
  final String productId;
  final String productName;
  final double price;
  final String imageUrl;
  // A callback function to execute when the card is tapped (e.g., to go to product details)
  final VoidCallback onTap;

  // Constructor to initialize the widget with the required data
  const ProductCard({
    super.key,
    required this.productId,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  // Creates the mutable state object for this widget
  @override
  State<ProductCard> createState() => _ProductCardState();
}

// The State class for ProductCard, holding the quantity
class _ProductCardState extends State<ProductCard> {
  // This is the internal state that this widget manages
  int _quantity = 1;

  // Method to increment the quantity
  void _incrementQuantity() {
    // setState rebuilds the widget with the new state value
    setState(() {
      _quantity++;
    });
  }

  // Method to decrement the quantity
  void _decrementQuantity() {
    // A business rule: don't allow quantity to go below 1
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  // The build method describes the UI of the widget
  @override
  Widget build(BuildContext context) {
    // Get the app's current theme and text theme for styling
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Use a Card widget for a standard container with shadow and rounded corners
    return Card(
      // InkWell makes the whole card tappable and provides ripple effects
      child: InkWell(
        // Use the onTap function passed in from the parent widget
        onTap: widget.onTap,
        // Customize the ripple effect colors
        splashColor: theme.colorScheme.primary.withAlpha(25),
        highlightColor: theme.colorScheme.primary.withAlpha(13),
        // Ensure the ripple effect honors the card's rounded corners
        borderRadius: BorderRadius.circular(12),
        // The main layout of the card is a vertical Column
        child: Column(
          // Make the column's children stretch to fill the card's width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- IMAGE SECTION ---
            // AspectRatio forces its child to have a specific shape
            AspectRatio(
              aspectRatio: 1.0, // 1.0 means the width and height are equal (a square)
              // Image.network loads the image from the provided URL
              child: Image.network(
                widget.imageUrl, // Access the imageUrl from the parent widget
                fit: BoxFit.cover, // Cover the entire space, cropping if necessary
                // loadingBuilder shows a widget while the image is loading
                loadingBuilder: (context, child, loadingProgress) {
                  // If loadingProgress is null, the image is loaded, so show it
                  if (loadingProgress == null) return child;
                  // Otherwise, show a loading spinner
                  return Center(
                    child: CircularProgressIndicator(
                      color: theme.colorScheme.primary,
                    ),
                  );
                },
                // errorBuilder shows a widget if the image fails to load
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(Icons.broken_image, size: 40, color: Colors.grey[400]),
                  );
                },
              ),
            ),

            // --- DIVIDER ---
            // A thin horizontal line to separate image from content
            Divider(
              height: 1, // Takes up 1 logical pixel of vertical space
              thickness: 1,
              color: Colors.grey[200],
              indent: 12, // Adds 12px of space on the left
              endIndent: 12, // Adds 12px of space on the right
            ),

            // --- CONTENT SECTION ---
            // Expanded takes up all remaining vertical space in the Column
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                // This Column holds all the text and buttons
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // This is the key layout rule:
                  // It pushes the first child (Name) to the top
                  // and the second child (Price/Buttons) to the bottom.
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    // --- CHILD 1: PRODUCT NAME ---
                    Text(
                      widget.productName, // Access data from the parent widget
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 2, // Limit to two lines
                      overflow: TextOverflow.ellipsis, // Add '...' if text is too long
                    ),

                    // --- CHILD 2: PRICE & BUTTONS ---
                    // This Column groups the price and buttons together
                    // so MainAxisAlignment.spaceBetween treats them as one group.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // --- Product Price ---
                        Text(
                          // Format the price to 2 decimal places
                          '₱ ${widget.price.toStringAsFixed(2)}',
                          style: textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // A small vertical gap
                        const SizedBox(height: 8),

                        // --- QUANTITY & ADD TO CART ROW ---
                        // Consumer listens to CartProvider for changes
                        Consumer<CartProvider>(
                          builder: (context, cart, child) {
                            // A Row to lay out the controls horizontally
                            return Row(
                              // Push quantity controls to the left, cart button to the right
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [

                                // --- Quantity Controls ---
                                Row(
                                  children: [
                                    // --- Decrement Button ---
                                    IconButton.filledTonal(
                                      onPressed: _decrementQuantity, // Call our state method
                                      icon: const Icon(Icons.remove),
                                      iconSize: 14,
                                      visualDensity: VisualDensity.compact, // Makes it smaller
                                      style: IconButton.styleFrom(
                                        // A subtle background color from the theme
                                        backgroundColor: theme.colorScheme.primary.withAlpha(25),
                                      ),
                                    ),

                                    // --- Quantity Text ---
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                      child: Text(
                                        '$_quantity', // Display the current quantity state
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    // --- Increment Button ---
                                    IconButton.filled(
                                      onPressed: _incrementQuantity, // Call our state method
                                      icon: const Icon(Icons.add),
                                      iconSize: 14,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),

                                // --- Add to Cart Button ---
                                IconButton.filled(
                                  onPressed: () {
                                    // Use the CartProvider to add the item to the cart
                                    cart.addItem(
                                      widget.productId,
                                      widget.productName,
                                      widget.price,
                                      _quantity, // Pass the current quantity
                                    );

                                    // Show a confirmation message
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added $_quantity x ${widget.productName} to cart!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.shopping_cart_outlined),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}