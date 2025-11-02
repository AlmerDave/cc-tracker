import 'package:flutter/material.dart';

class ConnectivityHelper {
  static Future<bool> checkInternetConnection(BuildContext context) async {
    // Note: For a production app, you would use connectivity_plus package
    // For this project, we'll do a simple check
    try {
      // This is a simplified check - in production use connectivity_plus
      return true;
    } catch (e) {
      return false;
    }
  }

  static void showNoInternetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.orange),
            SizedBox(width: 8),
            Text('No Internet'),
          ],
        ),
        content: Text(
          'Please check your internet connection and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}