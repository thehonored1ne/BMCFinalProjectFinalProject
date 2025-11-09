// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the ChatScreen to navigate to
import 'package:ecommerce_app/screens/chat_screen.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';

// A stateless widget to display a list of all active user chats
class AdminChatListScreen extends StatelessWidget {
  // Standard constructor for the stateless widget
  const AdminChatListScreen({super.key});

  @override
  // The build method describes the UI
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Chats'),
      ),
      // Use a StreamBuilder to get a real-time list of all chat rooms
      body: StreamBuilder<QuerySnapshot>(
        // Define the stream to listen to
        stream: FirebaseFirestore.instance
            .collection('chats') // Get documents from the 'chats' collection
        // Order the chats by the 'lastMessageAt' timestamp,
        // showing the most recent chats first.
            .orderBy('lastMessageAt', descending: true)
            .snapshots(), // Get a real-time stream

        // The builder function rebuilds the UI on new stream events
        builder: (context, snapshot) {
          // --- Handle Stream States ---
          // 1. If loading, show a spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. If error, show an error message
          // (This often happens if the required Firestore index is missing)
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    'Error: ${snapshot.error} \n\n (Have you created the Firestore Index?)'));
          }
          // 3. If no data, show a "no chats" message
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No active chats.'));
          }

          // --- Display Data ---
          // 4. If we have data, get the list of chat room documents
          final chatDocs = snapshot.data!.docs;

          // Build a scrolling list of the chats
          return ListView.builder(
            itemCount: chatDocs.length, // Total number of chats
            itemBuilder: (context, index) {
              // Get the specific chat document and its data
              final chatDoc = chatDocs[index];
              final chatData = chatDoc.data() as Map<String, dynamic>;

              // --- Extract Data for Display ---
              // The chat room ID is the document's ID (which is the user's ID)
              final String userId = chatDoc.id;
              // Get the user's email, or use their ID as a fallback
              final String userEmail =
                  chatData['userEmail'] ?? 'User ID: $userId';
              // Get the last message, or '...' as a fallback
              final String lastMessage = chatData['lastMessage'] ?? '...';
              // Get the number of messages unread by the admin
              final int unreadCount = chatData['unreadByAdminCount'] ?? 0;

              // --- Build the ListTile for this Chat Room ---
              return ListTile(
                leading: const Icon(Icons.person), // An icon for the user
                // Show the user's email or ID in bold
                title: Text(userEmail,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                // Show a one-line preview of the last message
                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // Add '...' if too long
                ),
                // The trailing widget on the right side
                trailing: unreadCount > 0
                // If there are unread messages, show a Badge
                    ? Badge(
                  label: Text('$unreadCount'), // The number of unread messages
                  child: const Icon(Icons.arrow_forward_ios),
                )
                // Otherwise, just show the arrow icon
                    : const Icon(Icons.arrow_forward_ios),

                // When the admin taps this chat row:
                onTap: () {
                  // Navigate to the individual ChatScreen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        // Pass the chatRoomId (the user's ID)
                        chatRoomId: userId,
                        // Pass the user's email to display in the app bar
                        userName: userEmail,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}