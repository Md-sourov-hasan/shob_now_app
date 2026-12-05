import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';

class AppSnackbar {
  AppSnackbar._();

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();
  static String? _pendingError;

  static void showApiError(String message, {String title = 'Request failed'}) {
    final messenger = messengerKey.currentState;
    if (message.trim().isEmpty) return;
    if (messenger == null) {
      _pendingError = message;
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          backgroundColor: Colors.transparent,
          content: AwesomeSnackbarContent(
            title: title,
            message: message,
            contentType: ContentType.failure,
          ),
        ),
      );
  }

  static void flushPending() {
    final message = _pendingError;
    if (message == null || messengerKey.currentState == null) return;
    _pendingError = null;
    showApiError(message);
  }
}
