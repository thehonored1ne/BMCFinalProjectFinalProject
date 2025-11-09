// Import Cloud Firestore for database access
import 'package:cloud_firestore/cloud_firestore.dart';
// Import the custom ChatBubble widget
import 'package:ecommerce_app/widgets/chat_bubble.dart';
// Import Firebase Auth to get the current user
import 'package:firebase_auth/firebase_auth.dart';
// Import Flutter's material design widgets
import 'package:flutter/material.dart';
// Import the logger for debugging
import 'package:logger/logger.dart';

// Initialize a logger instance
var logger = Logger();

// A StatefulWidget is used because the screen manages
// text input, scrolling, and real-time data.
class ChatScreen extends StatefulWidget {
  // The unique ID for this chat room (often the user's UID)
  final String chatRoomId;
  // An optional display name for the app bar (e.g., if an admin is viewing)
  final String? userName;

  // Constructor to initialize the screen with the chatRoomId
  const ChatScreen({
    super.key,
    required this.chatRoomId,
    this.userName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

// The State class for ChatScreen
class _ChatScreenState extends State<ChatScreen> {
  // Instances of Firebase services
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Controller for the text input field
  final TextEditingController _messageController = TextEditingController();
  // Controller for the message list to enable automatic scrolling
  final ScrollController _scrollController = ScrollController();

  // Called once when the widget is first inserted into the widget tree
  @override
  void initState() {
    super.initState();
    // When the screen loads, mark messages as read
    _markMessagesAsRead();
  }

  // This function updates the 'unread' count for the chat room in Firestore
  Future<void> _markMessagesAsRead() async {
    // Get the current user
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return; // Exit if no user is logged in

    // Check if the current user is the *owner* of the chat (the regular user)
    if (currentUser.uid == widget.chatRoomId) {
      // If it's the user, reset the user's unread count
      await _firestore.collection('chats').doc(widget.chatRoomId).set({
        'unreadByUserCount': 0,
      }, SetOptions(merge: true)); // merge: true prevents overwriting other fields
    }
    // Otherwise, the current user must be the *admin*
    else {
      // If it's the admin, reset the admin's unread count
      await _firestore.collection('chats').doc(widget.chatRoomId).set({
        'unreadByAdminCount': 0,
      }, SetOptions(merge: true));
    }
  }

  // This function sends a new message to Firestore
  Future<void> _sendMessage() async {
    // If the message is empty or just whitespace, do nothing
    if (_messageController.text.trim().isEmpty) return;

    // Get the current user
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return; // Exit if no user is logged in

    // Get the message text and clear the input field
    final String messageText = _messageController.text.trim();
    _messageController.clear();

    // Use a server timestamp to ensure correct message ordering
    final timestamp = FieldValue.serverTimestamp();

    try {
      // --- 1. Add the message to the 'messages' subcollection ---
      await _firestore
          .collection('chats') // Go to the 'chats' collection
          .doc(widget.chatRoomId) // Find the specific chat room
          .collection('messages') // Go to its 'messages' subcollection
          .add({
        // Add a new message document
        'text': messageText,
        'createdAt': timestamp,
        'senderId': currentUser.uid,
        'senderEmail': currentUser.email,
      });

      // --- 2. Update the parent 'chats' document (for chat lists/previews) ---
      Map<String, dynamic> parentDocData = {
        'lastMessage': messageText, // Show the last message
        'lastMessageAt': timestamp, // For sorting chat rooms
      };

      // Check who is sending the message to update the correct unread counter
      if (currentUser.uid == widget.chatRoomId) {
        // If the *user* is sending, update their email (if needed)
        parentDocData['userEmail'] = currentUser.email;
        // And increment the *admin's* unread count
        parentDocData['unreadByAdminCount'] = FieldValue.increment(1);
      } else {
        // If the *admin* is sending, increment the *user's* unread count
        parentDocData['unreadByUserCount'] = FieldValue.increment(1);
      }

      // --- 3. Save the update to the parent 'chats' document ---
      await _firestore
          .collection('chats')
          .doc(widget.chatRoomId)
          .set(parentDocData, SetOptions(merge: true));

      // --- 4. Animate the scroll controller to the bottom ---
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent, // Go to the very end
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (e) {
      // Log any errors
      logger.e("Error sending message: $e");
    }
  }

  // The build method describes the UI of the screen
  @override
  Widget build(BuildContext context) {
    // Get the current user (used to determine if a message is from 'me')
    final User? currentUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        // Use the provided userName, or 'Contact Admin' as a fallback
        title: Text(widget.userName ?? 'Contact Admin'),
      ),
      // The body is a Column: chat list on top, input bar on bottom
      body: Column(
        children: [
          // --- Chat Message List ---
          // Expanded makes this widget take all available vertical space
          Expanded(
            // StreamBuilder rebuilds the UI whenever new data
            // arrives from the Firestore stream
            child: StreamBuilder<QuerySnapshot>(
              // Listen to the 'messages' subcollection
              stream: _firestore
                  .collection('chats')
                  .doc(widget.chatRoomId)
                  .collection('messages')
              // Order by time, oldest first
                  .orderBy('createdAt', descending: false)
                  .snapshots(), // Get a real-time stream

              // The builder function defines what to show based on the stream's state
              builder: (context, snapshot) {
                // 1. If loading, show a spinner
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // 2. If error, show an error message
                if (snapshot.hasError) {
                  return Center(
                      child: Text(
                          'Error: ${snapshot.error}\n\n(Have you created the Firestore Index?)'));
                }
                // 3. If no data, show a "start chat" message
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Say hello!'));
                }

                // 4. If we have data, get the list of message documents
                final messages = snapshot.data!.docs;

                // Build a scrollable list of messages
                return ListView.builder(
                  controller: _scrollController, // Attach the scroll controller
                  itemCount: messages.length, // Number of messages
                  itemBuilder: (context, index) {
                    // Get the data for a single message
                    final messageData =
                    messages[index].data() as Map<String, dynamic>;
                    // Return our custom ChatBubble widget
                    return ChatBubble(
                      message: messageData['text'] ?? '',
                      // Set 'isCurrentUser' by comparing the senderId
                      // with the currently logged-in user's ID
                      isCurrentUser:
                      messageData['senderId'] == currentUser!.uid,
                    );
                  },
                );
              },
            ),
          ),

          // --- Message Input Bar ---
          Padding(
            padding: const EdgeInsets.all(8.0),
            // A Row to hold the text field and send button
            child: Row(
              children: [
                // Expanded makes the text field take all available horizontal space
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(),
                    ),
                    // Allow sending by pressing 'Enter'/'Done' on the keyboard
                    onSubmitted: (value) => _sendMessage(),
                  ),
                ),
                // The "Send" button
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage, // Call our function
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}