import 'package:flutter/material.dart';

final GlobalKey<ScaffoldMessengerState> appScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showAppToast(String message, {bool isError = true}) {
  final messenger = appScaffoldMessengerKey.currentState;
  if (messenger == null || message.isEmpty) {
    return;
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFF8E2F28) : null,
        duration: const Duration(seconds: 4),
      ),
    );
}
