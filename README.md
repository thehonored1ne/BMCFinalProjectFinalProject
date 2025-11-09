👜 Designer Bag Marketplace App

This is a full-featured, cross-platform e-commerce application built with Flutter and powered by Firebase. It is designed for a high-end marketplace, featuring real-time state management, secure user authentication, and a complete admin management system.

✨ Design & Theme

The application uses a Classic Elegance color scheme (Black, White, and Beige Gold) to convey luxury, simplicity, and confidence, ensuring that the focus remains on the product imagery. The typography is set to Inter via google_fonts to provide a clean, modern aesthetic and proper support for currency symbols like the Filipino Peso (₱).

🚀 Core Features

For Customers (User Role)

Authentication & Profile: Secure sign-up/login. Users can view their email and securely change their password.

Persistent Cart: The shopping cart state is saved to Firestore, ensuring items are retained across sessions and devices.

Product Catalog: Products are displayed in a responsive grid, loaded in real-time from Firestore.

Checkout Flow: Multi-step process including cart totals (Subtotal, VAT 12%, Total) and simulated payment confirmation.

Order History: Users can view a real-time list of all their past orders and track their current status.

User Notifications: A dedicated notifications screen updates in real-time when an order status changes.

Live Admin Chat: A Floating Action Button (FAB) allows users to initiate a real-time chat with the site administrator.

For Administrators (Admin Role)

Role-Based Access: Automatic routing to the Admin Panel upon login.

Live Chat Management:

Badge Notification: The Admin Panel icon on the HomeScreen shows a badge count of all unread conversations.

Chat List: The "View User Chats" button on the Admin Panel also shows the unread badge count.

Admins can view and reply to all user chats in real-time.

Inventory Management (New):

Add Product: A robust form for entering product name, description, price, and image URL.

Edit/Delete Products: A dedicated screen to view the entire product catalog and use dialogs to modify or permanently remove items from the store.

Order Management: Admins can view all customer orders and quickly update their status (Pending, Processing, Shipped, etc.), which triggers a push notification to the customer.

🛠️ Tech Stack

Framework: Flutter 3.x

Language: Dart

State Management: provider

Backend: Firebase

firebase_auth: User authentication and state listening.

cloud_firestore: Real-time database for products, carts, orders, and chats.

firebase_options: Generated configuration for cross-platform support.

Utilities: google_fonts, intl, logger.

⚙️ Setup and Run

1. Prerequisites

Flutter SDK installed and configured.

Firebase project created in the Console.

FlutterFire CLI installed globally.

2. Firebase Configuration

Run flutter pub get in your project root.

Run flutterfire configure and select your Firebase project to generate the lib/firebase_options.dart file.

3. Firestore Indexes (Crucial)

Due to the complex queries (like ordering and filtering in AdminChatListScreen and HomeScreen), you must create the required Firestore indexes.

Run the app (flutter run).

Log in as an admin user (if possible) or navigate through all pages.

Monitor the debug console: when an index is missing, Firebase prints an error URL.

Click the URL and click "Create" in the Firebase Console. You will need to do this for queries involving:

chats (filtered by unreadByAdminCount)

products (ordered by createdAt)

orders (filtered by userId and ordered by createdAt)

4. Running the App

# Clean project cache
flutter clean

# Run the application
flutter run
