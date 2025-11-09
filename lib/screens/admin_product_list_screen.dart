import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminProductListScreen extends StatefulWidget {
  const AdminProductListScreen({super.key});

  @override
  State<AdminProductListScreen> createState() => _AdminProductListScreenState();
}

class _AdminProductListScreenState extends State<AdminProductListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GlobalKey<FormState> _dialogFormKey = GlobalKey<FormState>();

  // --- LOGIC METHODS ---

  // Deletes a product document after confirmation
  Future<void> _deleteProduct(String productId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to remove this product permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _firestore.collection('products').doc(productId).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product removed successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete product: $e')),
      );
    }
  }

  // Updates the product data in Firestore
  Future<void> _updateProduct(
      String productId,
      String name,
      String description,
      double price,
      String imageUrl,
      ) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update product: $e')),
      );
    }
  }

  // Shows a dialog pre-filled with the current product data for editing
  void _showEditDialog(String productId, Map<String, dynamic> currentData) {
    // Initialize controllers with current data
    final nameCtrl = TextEditingController(text: currentData['name']);
    final descCtrl = TextEditingController(text: currentData['description']);
    final priceCtrl = TextEditingController(text: (currentData['price'] as num).toString());
    final urlCtrl = TextEditingController(text: currentData['imageUrl']);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Product'),
          // Add vertical padding around the content for better spacing
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0), // L,T,R,B
          content: SingleChildScrollView(
            child: Form(
              key: _dialogFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                // Apply constant vertical spacing between each input field
                children: [
                  // Name Field
                  TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
                  const SizedBox(height: 16), // Spacer

                  // Description Field
                  TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
                  const SizedBox(height: 16), // Spacer

                  // Price Field
                  TextFormField(
                    controller: priceCtrl,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                    validator: (v) => double.tryParse(v!) == null ? 'Invalid price' : null,
                  ),
                  const SizedBox(height: 16), // Spacer

                  // Image URL Field
                  TextFormField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Image URL'), keyboardType: TextInputType.url),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!_dialogFormKey.currentState!.validate()) return;

                await _updateProduct(
                  productId,
                  nameCtrl.text,
                  descCtrl.text,
                  double.parse(priceCtrl.text),
                  urlCtrl.text,
                );

                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                } // Close dialog after successful update
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('products')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No products found in the catalog.'));
          }

          final products = snapshot.data!.docs;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final productDoc = products[index];
              final data = productDoc.data() as Map<String, dynamic>;
              final price = (data['price'] as num).toDouble();

              return ListTile(
                leading: SizedBox(
                  width: 50,
                  height: 50,
                  child: Image.network(data['imageUrl'] ?? '', fit: BoxFit.cover, errorBuilder: (ctx, e, s) => const Icon(Icons.error)),
                ),
                title: Text(data['name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Price: ₱${price.toStringAsFixed(2)}'),
                onTap: () => _showEditDialog(productDoc.id, data),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Edit Icon
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditDialog(productDoc.id, data),
                    ),
                    // Delete Icon
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteProduct(productDoc.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}