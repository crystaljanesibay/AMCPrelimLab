import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'package:google_fonts/google_fonts.dart';

const Color brick = Color(0xFF9E5647);
const Color forest = Color(0xFF3F5C55);


class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUserMessage;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🤖 AI ICON (LEFT)
          if (!isUser)
            const Padding(
              padding: EdgeInsets.only(right: 8, top: 4),
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFF4F6F63),
                child: Icon(Icons.smart_toy, size: 16, color: Colors.white),
              ),
            ),

          // 💬 MESSAGE BUBBLE
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser
                    ? brick
                    : forest,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: GoogleFonts.poppins(fontSize: 16),  ///
              ),
            ),
          ),

          // 👤 USER ICON (RIGHT)
          if (isUser)
            const Padding(
              padding: EdgeInsets.only(left: 8, top: 4),
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFD9A98C),
                child: Icon(Icons.person, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}