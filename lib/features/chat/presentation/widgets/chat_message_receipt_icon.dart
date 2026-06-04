import 'package:flutter/material.dart';

import '../../domain/models/chat_message_receipt_state.dart';

/// Single / double tick icons for outbound messages (WhatsApp-style).
class ChatMessageReceiptIcon extends StatelessWidget {
  const ChatMessageReceiptIcon({
    required this.state,
    super.key,
  });

  final ChatMessageReceiptState state;

  static const Color _grey = Color(0xFF94A3B8);
  static const Color _blue = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      ChatMessageReceiptState.read => _blue,
      _ => _grey,
    };
    final isDouble = switch (state) {
      ChatMessageReceiptState.delivered => true,
      ChatMessageReceiptState.read => true,
      _ => false,
    };

    if (!isDouble) {
      return Icon(Icons.check, size: 14, color: color);
    }

    return SizedBox(
      width: 18,
      height: 14,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            child: Icon(Icons.check, size: 14, color: color),
          ),
          Positioned(
            left: 5,
            child: Icon(Icons.check, size: 14, color: color),
          ),
        ],
      ),
    );
  }
}
