// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the screen to manage all orders
import 'package:ecommerce_app/screens/admin_order_screen.dart';
// Import the screen to view the list of user chats
import 'package:ecommerce_app/screens/admin_chat_list_screen.dart';
import 'package:ecommerce_app/screens/admin_product_list_screen.dart';

// A StatefulWidget is used because this screen manages form input
// and a loading state.
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  // A GlobalKey to uniquely identify the Form, used for validation
  final _formKey = GlobalKey<FormState>();

  // Text editing controllers to manage the input from the text fields
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();

  // A boolean to track the loading state (e.g., when uploading a product)
  bool _isLoading = false;

  // An instance of the Firebase Firestore database
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Dispose is called when the widget is permanently removed from the tree
  @override
  void dispose() {
    // It's important to dispose of controllers to free up resources
    // and prevent memory leaks.
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // This function handles the logic for adding a new product to Firestore
  Future<void> _uploadProduct() async {
    // 1. Check if the form is valid based on the validators in each field
    if (!_formKey.currentState!.validate()) {
      return; // If not valid, stop the function
    }

    // 2. Set loading to true to show a progress indicator
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Get the trimmed image URL from the controller
      String imageUrl = _imageUrlController.text.trim();

      // 4. Add a new document to the 'products' collection in Firestore
      await _firestore.collection('products').add({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        // Use double.tryParse for safe conversion from text to a number
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(), // Add a server timestamp
      });

      // 5. Show a success message if the upload was successful
      if (!mounted) return; // Check if the widget is still on screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product uploaded successfully!')),
      );

      // 6. Reset the form and clear all text controllers
      _formKey.currentState!.reset();
      _nameController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _imageUrlController.clear();
    } catch (e) {
      // 7. Handle any errors during the upload
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload product: $e')),
      );
    } finally {
      // 8. 'finally' block always runs, whether it succeeded or failed
      // Set loading to false to hide the progress indicator
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // The build method describes the UI of the screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      // SingleChildScrollView allows the screen to scroll,
      // which is essential for forms that might be
      // obscured by the keyboard.
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          // The Form widget that holds and validates the text fields
          child: Form(
            key: _formKey, // Attach the global key
            child: Column(
              // Make all children (like buttons) stretch to fill the width
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Navigation Buttons ---
                // Button to navigate to the order management screen
                ElevatedButton.icon(
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Manage All Orders'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color.fromARGB(255, 116, 41, 126),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  onPressed: () {
                    // Navigate to the AdminOrderScreen
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AdminOrderScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 30, thickness: 1), // A visual separator

                const SizedBox(height: 10),


                // --- CHAT LIST BADGE LOGIC ---
                // We listen to the same stream as the AppBar icon to get the count
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('chats')
                      .where('unreadByAdminCount', isGreaterThan: 0)
                      .snapshots(),
                  builder: (context, snapshot) {
                    int unreadCount = 0;
                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      // The count is the number of chat documents that have unread messages
                      unreadCount = snapshot.data!.docs.length;
                    }

                    return ElevatedButton.icon(
                      icon: Badge(
                        label: Text('$unreadCount'),
                        isLabelVisible: unreadCount > 0,
                        // The badge content is wrapped around the chat icon
                        child: const Icon(Icons.chat_bubble_outline),
                      ),
                      label: const Text('View User Chats'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AdminChatListScreen(),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 30),

                ElevatedButton.icon(
                  icon: const Icon(Icons.inventory),
                  label: const Text('Manage Products (Edit/Delete)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[800], // Distinct color for management
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AdminProductListScreen(), // Navigate to the new screen
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // --- Add Product Form Title ---
                const Text(
                  'Add New Product',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // --- Image URL Field ---
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                  keyboardType: TextInputType.url, // Use URL keyboard
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an image URL';
                    }
                    // Basic check for a valid-looking URL
                    if (!value.startsWith('http')) {
                      return 'Please enter a valid URL (e.g., http://...)';
                    }
                    return null; // Return null if valid
                  },
                ),
                const SizedBox(height: 16),

                // --- Product Name Field ---
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a name' : null,
                ),
                const SizedBox(height: 16),

                // --- Description Field ---
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3, // Makes the field taller for more text
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a description' : null,
                ),
                const SizedBox(height: 16),

                // --- Price Field ---
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number, // Use number keyboard
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a price';
                    }
                    // Check if the input is a valid number
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null; // Return null if valid
                  },
                ),
                const SizedBox(height: 20),

                // --- Upload Button ---
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  // Disable the button if _isLoading is true
                  onPressed: _isLoading ? null : _uploadProduct,
                  // Show a spinner or text based on the loading state
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Upload Product'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}