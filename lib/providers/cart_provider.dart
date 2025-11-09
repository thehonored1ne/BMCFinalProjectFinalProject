// For using StreamSubscription to manage listeners
import 'dart:async';
// For using 'with ChangeNotifier' for state management
import 'package:flutter/foundation.dart';
// For Firebase Authentication (getting user ID, listening to auth state)
import 'package:firebase_auth/firebase_auth.dart';
// For Cloud Firestore database (saving carts, placing orders)
import 'package:cloud_firestore/cloud_firestore.dart';
// For logging debug and error messages
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// --- DATA MODEL ---
// A simple data class to represent an item in the shopping cart
class CartItem {
  final String id; // Product ID
  final String name; // Product name
  final double price; // Price of a single item
  int quantity; // How many of this item are in the cart

  // Constructor for creating a new CartItem
  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1, // Default quantity is 1
  });

  // A 'toJson' method to convert the CartItem object into a Map.
  // This is needed for saving the cart to Firestore, which stores data as Maps.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  // A 'fromJson' factory constructor to create a CartItem from a Map.
  // This is used when loading the cart from Firestore.
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      name: json['name'],
      price: json['price'], // Note: Assumes price is stored as double in FS
      quantity: json['quantity'],
    );
  }
}

// --- PROVIDER CLASS ---
// This class manages the application's shopping cart state.
// It 'mixes in' ChangeNotifier, which allows widgets to 'listen' to it for updates.
class CartProvider with ChangeNotifier {
  // The private list of cart items.
  // Widgets will not access this directly.
  List<CartItem> _items = [];

  // A public 'getter' to allow widgets to read the list of items.
  List<CartItem> get items => _items;

  // Private variables to store the user's ID and the auth listener
  String? _userId;
  StreamSubscription? _authSubscription;

  // Instances of Firebase services
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- COMPUTED PROPERTIES ---

  // A 'getter' that calculates the total number of items in the cart.
  // It sums the 'quantity' of each CartItem.
  int get itemCount {
    // 'fold' is like a reduce function: starts at 0 and adds item.quantity for each item
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  // A 'getter' that calculates the subtotal (price before tax)
  double get subtotal {
    double total = 0.0;
    for (var item in _items) {
      total += (item.price * item.quantity);
    }
    return total;
  }

  // A 'getter' that calculates the Value Added Tax (VAT) at 12%
  double get vat {
    return subtotal * 0.12;
  }

  // A 'getter' for the final price including tax
  double get totalPriceWithVat {
    return subtotal + vat;
  }

  // --- CONSTRUCTOR & AUTH HANDLING ---

  // The constructor is called when the provider is first created.
  CartProvider() {
    logger.i('CartProvider initialized');

    // Listen to changes in the user's authentication state (login/logout)
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        // User logged out
        logger.i('User logged out, clearing cart.');
        _userId = null;
        _items = []; // Clear the local cart
      } else {
        // User logged in
        logger.i('User logged in: ${user.uid}. Fetching cart...');
        _userId = user.uid;
        _fetchCart(); // Load the user's cart from Firestore
      }
      // Notify any listening widgets that the cart has changed
      notifyListeners();
    });
  }

  // --- PRIVATE FIRESTORE METHODS ---

  // Fetches the user's cart from the 'userCarts' collection in Firestore.
  Future<void> _fetchCart() async {
    // If there's no user, do nothing.
    if (_userId == null) return;

    try {
      // Get the document specific to this user
      final doc = await _firestore.collection('userCarts').doc(_userId).get();

      // Check if the document exists and has data
      if (doc.exists && doc.data()!['cartItems'] != null) {
        // Get the list of items from the document
        final List<dynamic> cartData = doc.data()!['cartItems'];

        // Convert the list of Maps into a list of CartItem objects
        _items = cartData.map((item) => CartItem.fromJson(item)).toList();
        logger.i('Cart fetched successfully: ${_items.length} items');
      } else {
        // If no cart exists in Firestore, start with an empty list
        _items = [];
      }
    } catch (e) {
      logger.e('Error fetching cart: $e');
      _items = []; // Default to an empty cart on error
    }
    // Notify listening widgets to rebuild with the fetched data
    notifyListeners();
  }

  // Saves the current local cart (_items) to Firestore.
  Future<void> _saveCart() async {
    // If there's no user, we can't save.
    if (_userId == null) return;

    try {
      // Convert the List<CartItem> into a List<Map<String, dynamic>>
      final List<Map<String, dynamic>> cartData =
      _items.map((item) => item.toJson()).toList();

      // 'set' will create the document if it doesn't exist or
      // overwrite it if it does.
      await _firestore.collection('userCarts').doc(_userId).set({
        'cartItems': cartData,
      });
      logger.i('Cart saved to Firestore');
    } catch (e) {
      logger.e('Error saving cart: $e');
    }
  }

  // --- PUBLIC CART MANAGEMENT METHODS ---

  // Adds a product to the cart.
  void addItem(String id, String name, double price, int quantity) {
    // Check if the item is already in the cart
    var index = _items.indexWhere((item) => item.id == id);

    if (index != -1) {
      // If item exists, just increase its quantity
      _items[index].quantity += quantity;
    } else {
      // If item is new, add it to the list
      _items.add(CartItem(
        id: id,
        name: name,
        price: price,
        quantity: quantity,
      ));
    }

    _saveCart(); // Save the updated cart to Firestore
    notifyListeners(); // Notify widgets to update
  }

  // Removes an item from the cart entirely, regardless of quantity.
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    _saveCart(); // Save the updated cart
    notifyListeners(); // Notify widgets
  }

  // Creates a new document in the 'orders' collection.
  Future<void> placeOrder() async {
    // Validate that the user is logged in and the cart is not empty
    if (_userId == null || _items.isEmpty) {
      throw Exception('Cart is empty or user is not logged in.');
    }

    try {
      // Get the current cart items in JSON format
      final List<Map<String, dynamic>> cartData =
      _items.map((item) => item.toJson()).toList();

      // Get all the calculated values
      final double sub = subtotal;
      final double v = vat;
      final double total = totalPriceWithVat;
      final int count = itemCount;

      // Add a new document to the 'orders' collection
      await _firestore.collection('orders').add({
        'userId': _userId,
        'items': cartData,
        'subtotal': sub,
        'vat': v,
        'totalPrice': total,
        'itemCount': count,
        'status': 'Pending', // Initial order status
        'createdAt': FieldValue.serverTimestamp(), // Use Firestore's clock
      });
      // Note: We don't clear the cart here, that's a separate step
    } catch (e) {
      logger.e('Error placing order: $e');
      rethrow; // Re-throw the error so the UI can catch it
    }
  }

  // Clears the cart both locally and in Firestore.
  Future<void> clearCart() async {
    // Clear the local list immediately
    _items = [];

    // If the user is logged in, clear their cart in Firestore as well
    if (_userId != null) {
      try {
        // Set the Firestore cart to an empty list
        await _firestore.collection('userCarts').doc(_userId).set({
          'cartItems': [],
        });
        logger.i('Firestore cart cleared.');
      } catch (e) {
        logger.e('Error clearing Firestore cart: $e');
      }
    }

    // Notify listeners that the cart is now empty
    notifyListeners();
  }

  // --- DISPOSE METHOD ---
  // This is a cleanup method called when the provider is no longer needed.
  @override
  void dispose() {
    logger.i('CartProvider disposed, canceling auth subscription.');
    // It's crucial to cancel the stream subscription to prevent memory leaks
    _authSubscription?.cancel();
    // Call the parent class's dispose method
    super.dispose();
  }
}