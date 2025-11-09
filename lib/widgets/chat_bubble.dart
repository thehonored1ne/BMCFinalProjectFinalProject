// Import Flutter's material design widgets
import 'package:flutter/material.dart';

// A stateless widget that represents a single chat message bubble
class ChatBubble extends StatelessWidget {
  // The text content of the message
  final String message;
  // A boolean to determine if this message was sent by the logged-in user
  final bool isCurrentUser;

  // Constructor to initialize the bubble with a message and user status
  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
  });

  @override
  // The build method describes the UI of the chat bubble
  Widget build(BuildContext context) {
    // A Container to align the chat bubble to the right or left
    return Container(
      // Use Alignment to push the bubble to the right for the current user
      // and to the left for the other user
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,

      // This inner Container is the visible chat bubble itself
      child: Container(
        // Constrain the bubble's width to a maximum of 70% of the screen width
        // This prevents a single bubble from taking up the whole screen
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),

        // Add padding inside the bubble for the text
        padding: const EdgeInsets.all(12),
        // Add margin outside the bubble for spacing between messages
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),

        // Style the bubble's appearance
        decoration: BoxDecoration(
          // Set the color based on who sent the message
          color: isCurrentUser ? Colors.deepPurple[400] : Colors.grey[200],
          // Add rounded corners to the bubble
          borderRadius: BorderRadius.circular(12),
        ),

        // The text message content
        child: Text(
          message,
          // Style the text color to be readable on the bubble's background
          style: TextStyle(
            color: isCurrentUser ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}