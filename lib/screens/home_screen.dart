// Import Firebase Authentication for user management
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the Admin Panel screen for navigation
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
// Import the custom ProductCard widget to display products
import 'package:ecommerce_app/widgets/product_card.dart';
// Import the Product Detail screen for navigation
import 'package:ecommerce_app/screens/product_detail_screen.dart';
// Import the CartProvider for state management (used by Consumer)
import 'package:ecommerce_app/providers/cart_provider.dart';
// Import the Cart screen for navigation
import 'package:ecommerce_app/screens/cart_screen.dart';
// Import the Provider package for state management
import 'package:provider/provider.dart';
// Import the Order History screen for navigation
import 'package:ecommerce_app/screens/order_history_screen.dart';
// Import the Profile screen for navigation
import 'package:ecommerce_app/screens/profile_screen.dart';
// Import the custom NotificationIcon widget
import 'package:ecommerce_app/widgets/notification_icon.dart';
// Import the Chat screen for navigation
import 'package:ecommerce_app/screens/chat_screen.dart';
// Import the logger for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// A StatefulWidget is used because this screen needs to fetch data (user role)
// when it first loads and manage that state.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE VARIABLES ---
  // A string to hold the user's role, defaulting to 'user'
  String _userRole = 'user';
  // An instance of the Firestore service
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- WIDGET LIFECYCLE ---
  // initState is called once when the widget is first inserted into the tree
  @override
  void initState() {
    super.initState();
    // Fetch the user's role as soon as the screen loads
    _fetchUserRole();
  }

  // --- LOGIC METHOD ---
  // Asynchronously fetches the user's role from the 'users' collection
  Future<void> _fetchUserRole() async {
    // Get the current user from Firebase Auth
    final User? user = FirebaseAuth.instance.currentUser;

    // If no user is logged in, do nothing
    if (user == null) return;
    try {
      // Get the user's document from Firestore using their UID
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // If the document exists and has data
      if (doc.exists && doc.data() != null) {
        // Check if the widget is still on screen before calling setState
        if (mounted) {
          // Update the state with the user's role
          setState(() {
            _userRole = doc.data()!['role'];
          });
        }
      }
    } catch (e) {
      // Log any errors
      logger.e("Error fetching user role: $e");
    }
  }

  // --- UI (BUILD METHOD) ---
  @override
  Widget build(BuildContext context) {
    // Get the current user (can be null if logged out)
    // This is safer to use inside 'build' than a class-level variable
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      // The top app bar
      appBar: AppBar(
        // Align the title to the left
        centerTitle: false,
        // Use a CircleAvatar to display the app logo in the title area
        title: CircleAvatar(
          radius: 25,
          backgroundImage: AssetImage(
            'assets/images/app_logo.png',
          ),
        ),

        // Action buttons displayed on the right side of the app bar
        actions: [
          // Use a Consumer to listen to CartProvider changes
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              // A Badge to show the number of items in the cart
              return Badge(
                // The text inside the badge
                label: Text(cart.itemCount.toString()),
                // Only show the badge if the item count is greater than 0
                isLabelVisible: cart.itemCount > 0,
                // The icon button that the badge is attached to
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    // Navigate to the CartScreen when tapped
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          // The custom notification icon (which manages its own badge)
          const NotificationIcon(),
          // Icon button for Order History
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'My Orders',
            onPressed: () {
              // Navigate to the OrderHistoryScreen
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            },
          ),

          if (_userRole == 'admin')
          // 1. Wrap the icon with a StreamBuilder
            StreamBuilder<QuerySnapshot>(
              // 2. Listen to chats where the admin has unread messages
              stream: _firestore
                  .collection('chats')
                  .where('unreadByAdminCount', isGreaterThan: 0)
                  .snapshots(),
              builder: (context, snapshot) {

                int unreadCount = 0;
                // 3. Get the count of unread *conversations*
                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  unreadCount = snapshot.data!.docs.length;
                }

                // 4. Return the Badge
                return Badge(
                  label: Text('$unreadCount'),
                  isLabelVisible: unreadCount > 0,
                  // 5. The child is your original IconButton
                  child: IconButton(
                    icon: const Icon(Icons.admin_panel_settings),
                    tooltip: 'Admin Panel',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AdminPanelScreen(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

          // Icon button for the Profile screen
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              // Navigate to the ProfileScreen
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      // The main body of the screen, showing the list of products
      body: StreamBuilder<QuerySnapshot>(
        // Listen to the 'products' collection in real-time
        stream: FirebaseFirestore.instance
            .collection('products')
            .orderBy('createdAt', descending: true) // Show newest first
            .snapshots(),
        // The builder function rebuilds the UI on new stream events
        builder: (context, snapshot) {
          // 1. Show a loading spinner while waiting for data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Show an error message if the stream fails
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // 3. Show a message if there are no products
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No products found. Add some in the Admin Panel!'),
            );
          }

          // 4. If we have data, get the list of product documents
          final products = snapshot.data!.docs;

          // Use a GridView.builder for an efficient 2-column layout
          return GridView.builder(
            padding: const EdgeInsets.all(8.0),
            // Grid layout configuration
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 columns
              crossAxisSpacing: 10, // Horizontal space between cards
              mainAxisSpacing: 10, // Vertical space between cards
              // The height-to-width ratio of each card
              // 0.5 means the card is twice as tall as it is wide
              childAspectRatio: 0.5,
            ),
            // The total number of items in the grid
            itemCount: products.length,
            // The function that builds each grid item (a ProductCard)
            itemBuilder: (context, index) {
              // Get the specific product document and its data
              final productDoc = products[index];
              final productData = productDoc.data() as Map<String, dynamic>;

              // Return the custom ProductCard widget
              return ProductCard(
                productId: productDoc.id, // Pass the document ID
                productName: productData['name'],
                // Safely get the price, defaulting to 0.0 if null
                price: (productData['price'] ?? 0).toDouble(),
                imageUrl: productData['imageUrl'],
                // Define the onTap action for this card
                onTap: () {
                  // Navigate to the ProductDetailScreen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        // Pass the product's data and ID to the detail screen
                        productData: productData,
                        productId: productDoc.id,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),

      // The Floating Action Button (FAB)
      // Conditionally displayed: only for 'user' role AND if logged in
      floatingActionButton: _userRole == 'user' && currentUser != null
      // Use a StreamBuilder to listen for unread chat messages
          ? StreamBuilder<DocumentSnapshot>(
        // Listen to the specific chat document for this user
        stream: _firestore
            .collection('chats')
            .doc(currentUser.uid)
            .snapshots(),
        builder: (context, snapshot) {
          // Default unread count is 0
          int unreadCount = 0;
          // If we have data and the document exists
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data();
            if (data != null) {
              // Safely get the unread count
              unreadCount =
                  (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
            }
          }

          // Use a Badge to show the unread count on the FAB
          return Badge(
            label: Text('$unreadCount'),
            isLabelVisible: unreadCount > 0, // Only show if > 0
            child: FloatingActionButton.extended(
              icon: const Icon(Icons.support_agent),
              label: const Text('Contact Admin'),
              onPressed: () {
                // Navigate to the ChatScreen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      // Pass the user's UID as the chat room ID
                      chatRoomId: currentUser.uid,
                    ),
                  ),
                );
              },
            ),
          );
        },
      )
          : null, // If admin or logged out, show no FAB
    );
  }
}